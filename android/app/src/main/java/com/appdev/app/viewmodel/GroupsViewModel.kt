package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.Group
import com.appdev.app.data.model.Prompt
import com.appdev.app.data.repository.AuthRepository
import com.appdev.app.data.repository.GroupRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.temporal.TemporalAdjusters
import javax.inject.Inject

sealed class GroupsSheet {
    data object Answer : GroupsSheet()
}

data class GroupsUiState(
    val me: Int? = null,
    val sheet: GroupsSheet? = null,
    val groups: List<Group>? = null,
    val selectedId: Int? = null,
    val prompts: List<Prompt> = emptyList(),
    val error: String? = null
) {
    val selected: Group?
        get() = groups.orEmpty().firstOrNull { it.id == selectedId }

    val current: Prompt?
        get() {
            val monday = LocalDate.now().with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY)).toString()
            return prompts.firstOrNull { it.weekStart == monday }
        }

    val answered: Boolean
        get() = current?.answers.orEmpty().any { it.user.id == me }
}

@HiltViewModel
class GroupsViewModel @Inject constructor(
    authRepository: AuthRepository,
    private val groupRepository: GroupRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(GroupsUiState(me = authRepository.session.value?.user?.id))
    val uiState = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        viewModelScope.launch {
            if (_uiState.value.groups == null) {
                _uiState.update { it.copy(error = null) }
            }
            groupRepository.getGroups()
                .onSuccess { groups ->
                    val selected = _uiState.value.selectedId?.takeIf { id -> groups.any { it.id == id } }
                        ?: groups.firstOrNull()?.id
                    _uiState.update { it.copy(groups = groups, selectedId = selected, error = null) }
                    selected?.let(::loadGroup)
                }
                .onFailure { e -> _uiState.update { it.copy(error = e.userMessage()) } }
        }
    }

    fun select(group: Group) {
        _uiState.update { it.copy(selectedId = group.id, prompts = emptyList()) }
        loadGroup(group.id)
    }

    fun showSheet(sheet: GroupsSheet?) {
        _uiState.update { it.copy(sheet = sheet) }
    }

    fun onAnswered() {
        showSheet(null)
        _uiState.value.selectedId?.let(::loadGroup)
    }

    private fun loadGroup(groupId: Int) {
        viewModelScope.launch {
            groupRepository.getPrompts(groupId).onSuccess { prompts ->
                _uiState.update { if (it.selectedId == groupId) it.copy(prompts = prompts) else it }
            }
        }
    }
}
