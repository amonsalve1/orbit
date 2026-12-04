package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.Send
import com.appdev.app.data.repository.ShelfRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class CapsuleUiState(
    val opened: Send? = null,
    val isSubmitting: Boolean = false,
    val error: String? = null
)

@HiltViewModel
class CapsuleViewModel @Inject constructor(
    private val shelfRepository: ShelfRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(CapsuleUiState())
    val uiState = _uiState.asStateFlow()

    fun setVerdict(sendId: Int, verdict: String) {
        if (_uiState.value.isSubmitting) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }
            shelfRepository.setVerdict(sendId, verdict)
                .onSuccess { send -> _uiState.update { it.copy(opened = send, isSubmitting = false) } }
                .onFailure { e -> _uiState.update { it.copy(isSubmitting = false, error = e.userMessage()) } }
        }
    }
}
