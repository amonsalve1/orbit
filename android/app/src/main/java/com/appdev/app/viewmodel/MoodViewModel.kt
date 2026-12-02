package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.Mood
import com.appdev.app.data.repository.ProfileRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class MoodUiState(
    val selected: Mood? = null,
    val isSubmitting: Boolean = false,
    val error: String? = null
)

@HiltViewModel
class MoodViewModel @Inject constructor(
    private val profileRepository: ProfileRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(MoodUiState())
    val uiState = _uiState.asStateFlow()

    fun select(mood: Mood) = _uiState.update { it.copy(selected = mood) }

    fun save(onSaved: () -> Unit) {
        val mood = _uiState.value.selected ?: return onSaved()
        if (_uiState.value.isSubmitting) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }
            profileRepository.setMood(mood.label)
                .onSuccess {
                    _uiState.value = MoodUiState()
                    onSaved()
                }
                .onFailure { e -> _uiState.update { it.copy(isSubmitting = false, error = e.userMessage()) } }
        }
    }
}
