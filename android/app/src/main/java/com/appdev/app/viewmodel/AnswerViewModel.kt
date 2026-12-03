package com.appdev.app.viewmodel

import android.net.Uri
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.repository.GroupRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.io.File
import javax.inject.Inject

data class AnswerUiState(
    val photo: Uri? = null,
    val audio: File? = null,
    val recording: Boolean = false,
    val isSubmitting: Boolean = false,
    val error: String? = null
) {
    val canSubmit: Boolean
        get() = (photo != null || audio != null) && !recording && !isSubmitting
}

@HiltViewModel
class AnswerViewModel @Inject constructor(
    private val groupRepository: GroupRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(AnswerUiState())
    val uiState = _uiState.asStateFlow()

    fun setPhoto(uri: Uri) = _uiState.update { it.copy(photo = uri) }

    fun setRecording(recording: Boolean, file: File? = null) {
        _uiState.update { it.copy(recording = recording, audio = file ?: it.audio) }
    }

    fun submit(promptId: Int, onDone: () -> Unit) {
        val state = _uiState.value
        if (!state.canSubmit) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }
            groupRepository.answer(promptId, state.photo, state.audio)
                .onSuccess {
                    _uiState.value = AnswerUiState()
                    onDone()
                }
                .onFailure { e -> _uiState.update { it.copy(isSubmitting = false, error = e.userMessage()) } }
        }
    }
}
