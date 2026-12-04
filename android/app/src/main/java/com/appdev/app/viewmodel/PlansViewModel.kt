package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.Group
import com.appdev.app.data.model.HomeDate
import com.appdev.app.data.model.OverlapEntry
import com.appdev.app.data.model.Plan
import com.appdev.app.data.repository.GroupRepository
import com.appdev.app.data.repository.PlanRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.async
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.time.LocalDate
import java.time.temporal.ChronoUnit
import javax.inject.Inject

sealed class PlansSheet {
    data object Dates : PlansSheet()
    data class Plan(val overlap: OverlapEntry) : PlansSheet()
}

data class PlansUiState(
    val homeDates: List<HomeDate>? = null,
    val sheet: PlansSheet? = null,
    val overlaps: List<OverlapEntry> = emptyList(),
    val plans: List<Plan> = emptyList(),
    val groups: List<Group> = emptyList(),
    val filter: Int? = null,
    val error: String? = null
) {
    val visibleOverlaps: List<OverlapEntry>
        get() {
            val group = groups.firstOrNull { it.id == filter } ?: return overlaps
            val ids = group.members.map { it.id }.toSet()
            return overlaps.filter { it.friend.id in ids }
        }

    val home: HomeDate?
        get() {
            val today = LocalDate.now()
            return homeDates.orEmpty()
                .filter { LocalDate.parse(it.endDate) >= today }
                .minByOrNull { it.startDate }
        }

    val daysUntilHome: Long?
        get() = home?.let { ChronoUnit.DAYS.between(LocalDate.now(), LocalDate.parse(it.startDate)) }

    fun planWith(friendId: Int): Plan? = plans.firstOrNull { it.friend.id == friendId || it.creator.id == friendId }
}

@HiltViewModel
class PlansViewModel @Inject constructor(
    private val planRepository: PlanRepository,
    private val groupRepository: GroupRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(PlansUiState())
    val uiState = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        viewModelScope.launch {
            if (_uiState.value.homeDates == null) {
                _uiState.update { it.copy(error = null) }
            }

            val homeDates = async { planRepository.getHomeDates() }
            val overlaps = async { planRepository.getOverlaps() }
            val plans = async { planRepository.getPlans() }
            val groups = async { groupRepository.getGroups() }

            homeDates.await()
                .onSuccess { list -> _uiState.update { it.copy(homeDates = list, error = null) } }
                .onFailure { e -> _uiState.update { it.copy(error = e.userMessage()) } }
            overlaps.await().onSuccess { list -> _uiState.update { it.copy(overlaps = list) } }
            plans.await().onSuccess { list -> _uiState.update { it.copy(plans = list) } }
            groups.await().onSuccess { list -> _uiState.update { it.copy(groups = list) } }
        }
    }

    fun setFilter(groupId: Int?) = _uiState.update { it.copy(filter = groupId) }

    fun showSheet(sheet: PlansSheet?) {
        _uiState.update { it.copy(sheet = sheet) }
    }

    fun onSheetDone() {
        showSheet(null)
        load()
    }

    fun cancel(plan: Plan) {
        viewModelScope.launch {
            planRepository.cancelPlan(plan.id).onSuccess { load() }
        }
    }
}
