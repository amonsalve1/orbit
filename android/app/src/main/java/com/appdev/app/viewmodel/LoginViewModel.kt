package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.repository.AuthRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

enum class LoginMode { LOGIN, REGISTER }

data class LoginUiState(
    val mode: LoginMode = LoginMode.LOGIN,
    val name: String = "",
    val username: String = "",
    val password: String = "",
    val isSubmitting: Boolean = false,
    val error: String? = null
) {
    val canSubmit: Boolean
        get() {
            val fieldsFilled = username.isNotBlank() && password.isNotEmpty()
            val nameFilled = mode == LoginMode.LOGIN || name.isNotBlank()
            return fieldsFilled && nameFilled && !isSubmitting
        }

    val submitTitle: String
        get() = if (mode == LoginMode.LOGIN) "log in" else "create account"

    val switchTitle: String
        get() = if (mode == LoginMode.LOGIN) "create an account" else "i already have an account"
}

@HiltViewModel
class LoginViewModel @Inject constructor(
    private val authRepository: AuthRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(LoginUiState())
    val uiState = _uiState.asStateFlow()

    fun setName(name: String) = _uiState.update { it.copy(name = name) }

    fun setUsername(username: String) = _uiState.update { it.copy(username = username) }

    fun setPassword(password: String) = _uiState.update { it.copy(password = password) }

    fun switchMode() {
        _uiState.update {
            it.copy(
                mode = if (it.mode == LoginMode.LOGIN) LoginMode.REGISTER else LoginMode.LOGIN,
                error = null
            )
        }
    }

    fun submit() {
        val state = _uiState.value
        if (!state.canSubmit) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }

            val username = state.username.trim()
            val result = when (state.mode) {
                LoginMode.LOGIN -> authRepository.login(username, state.password)
                LoginMode.REGISTER -> authRepository.register(state.name.trim(), username, state.password)
            }

            _uiState.update {
                it.copy(
                    isSubmitting = false,
                    error = result.exceptionOrNull()?.userMessage()
                )
            }
        }
    }
}
