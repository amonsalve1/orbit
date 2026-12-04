package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.repository.PlanRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.time.LocalDate
import javax.inject.Inject

data class PlanUiState(
    val title: String = "",
    val date: LocalDate? = null,
    val isSubmitting: Boolean = false,
    val error: String? = null
) {
    val canSubmit: Boolean
        get() = title.isNotBlank() && date != null && !isSubmitting
}

@HiltViewModel
class PlanViewModel @Inject constructor(
    private val planRepository: PlanRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(PlanUiState())
    val uiState = _uiState.asStateFlow()

    fun setTitle(title: String) = _uiState.update { it.copy(title = title) }

    fun setDate(date: LocalDate) = _uiState.update { it.copy(date = date) }

    fun submit(friendId: Int, onPlanned: () -> Unit) {
        val state = _uiState.value
        val date = state.date ?: return
        if (!state.canSubmit) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }
            planRepository.createPlan(friendId, state.title.trim(), date)
                .onSuccess {
                    _uiState.value = PlanUiState()
                    onPlanned()
                }
                .onFailure { e -> _uiState.update { it.copy(isSubmitting = false, error = e.userMessage()) } }
        }
    }
}
