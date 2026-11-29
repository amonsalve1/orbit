package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.remote.PulseSocket
import com.appdev.app.data.repository.AuthRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.distinctUntilChangedBy
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class RootViewModel @Inject constructor(
    authRepository: AuthRepository,
    private val pulseSocket: PulseSocket
) : ViewModel() {
    val session = authRepository.session

    init {
        viewModelScope.launch {
            session.distinctUntilChangedBy { it?.sessionToken }.collect { session ->
                if (session == null) pulseSocket.disconnect() else pulseSocket.connect(session.sessionToken)
            }
        }
    }

    override fun onCleared() {
        pulseSocket.disconnect()
    }
}
