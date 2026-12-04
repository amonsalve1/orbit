package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.HomeDate
import com.appdev.app.data.repository.PlanRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.time.LocalDate
import javax.inject.Inject

data class HomeDatesUiState(
    val isSubmitting: Boolean = false,
    val error: String? = null
)

@HiltViewModel
class HomeDatesViewModel @Inject constructor(
    private val planRepository: PlanRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(HomeDatesUiState())
    val uiState = _uiState.asStateFlow()

    fun save(existing: HomeDate?, start: LocalDate, end: LocalDate, onSaved: () -> Unit) {
        if (_uiState.value.isSubmitting || end < start) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }
            planRepository.saveHomeDates(existing, start, end)
                .onSuccess {
                    _uiState.value = HomeDatesUiState()
                    onSaved()
                }
                .onFailure { e -> _uiState.update { it.copy(isSubmitting = false, error = e.userMessage()) } }
        }
    }
}
