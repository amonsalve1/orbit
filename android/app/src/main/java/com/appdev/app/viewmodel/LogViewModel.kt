package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.CheckInMethod
import com.appdev.app.data.repository.FriendRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class LogUiState(
    val selected: CheckInMethod? = null,
    val isSubmitting: Boolean = false,
    val error: String? = null
) {
    val canSubmit: Boolean
        get() = selected != null && !isSubmitting
}

@HiltViewModel
class LogViewModel @Inject constructor(
    private val friendRepository: FriendRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(LogUiState())
    val uiState = _uiState.asStateFlow()

    fun select(method: CheckInMethod) = _uiState.update { it.copy(selected = method) }

    fun submit(friendId: Int, onDone: () -> Unit) {
        val how = _uiState.value.selected ?: return
        if (_uiState.value.isSubmitting) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }
            friendRepository.checkIn(friendId, how)
                .onSuccess {
                    _uiState.value = LogUiState()
                    onDone()
                }
                .onFailure { e -> _uiState.update { it.copy(isSubmitting = false, error = e.userMessage()) } }
        }
    }
}
