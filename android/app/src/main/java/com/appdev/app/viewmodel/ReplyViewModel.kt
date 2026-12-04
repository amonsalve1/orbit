package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.repository.ShelfRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class ReplyUiState(
    val text: String = "",
    val isSubmitting: Boolean = false,
    val error: String? = null
) {
    val canSubmit: Boolean
        get() = text.isNotBlank() && !isSubmitting
}

@HiltViewModel
class ReplyViewModel @Inject constructor(
    private val shelfRepository: ShelfRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(ReplyUiState())
    val uiState = _uiState.asStateFlow()

    fun setText(text: String) = _uiState.update { it.copy(text = text) }

    fun submit(itemId: Int, onSent: () -> Unit) {
        if (!_uiState.value.canSubmit) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }
            shelfRepository.reply(itemId, _uiState.value.text.trim())
                .onSuccess {
                    _uiState.value = ReplyUiState()
                    onSent()
                }
                .onFailure { e -> _uiState.update { it.copy(isSubmitting = false, error = e.userMessage()) } }
        }
    }
}
