package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.repository.FriendRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class QuestionUiState(
    val text: String = "",
    val isSubmitting: Boolean = false,
    val error: String? = null
) {
    val canSubmit: Boolean
        get() = text.isNotBlank() && !isSubmitting
}

@HiltViewModel
class QuestionViewModel @Inject constructor(
    private val friendRepository: FriendRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(QuestionUiState())
    val uiState = _uiState.asStateFlow()

    fun setText(text: String) = _uiState.update { it.copy(text = text) }

    fun submit(questionId: Int, onDone: () -> Unit) {
        if (!_uiState.value.canSubmit) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }
            friendRepository.answerQuestion(questionId, _uiState.value.text.trim())
                .onSuccess {
                    _uiState.value = QuestionUiState()
                    onDone()
                }
                .onFailure { e -> _uiState.update { it.copy(isSubmitting = false, error = e.userMessage()) } }
        }
    }
}
