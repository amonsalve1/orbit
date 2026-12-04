package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.OrbitFriend
import com.appdev.app.data.model.Ring
import com.appdev.app.data.model.User
import com.appdev.app.data.model.ring
import com.appdev.app.data.remote.PulseSocket
import com.appdev.app.data.repository.AuthRepository
import com.appdev.app.data.repository.FeedRepository
import com.appdev.app.data.repository.FriendRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.async
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class SystemUiState(
    val me: User? = null,
    val friends: List<OrbitFriend>? = null,
    val online: Set<Int> = emptySet(),
    val incoming: Int = 0,
    val pulsing: Int? = null,
    val pulsedBack: Int? = null,
    val toast: String? = null,
    val error: String? = null
) {
    val fading: OrbitFriend?
        get() = friends.orEmpty().filter { it.ring == Ring.OUTER }.maxByOrNull { it.daysSince }

    fun friendsIn(ring: Ring): List<OrbitFriend> = friends.orEmpty().filter { it.ring == ring }
}

@HiltViewModel
class SystemViewModel @Inject constructor(
    authRepository: AuthRepository,
    private val friendRepository: FriendRepository,
    private val feedRepository: FeedRepository,
    private val pulseSocket: PulseSocket
) : ViewModel() {
    private val _uiState = MutableStateFlow(SystemUiState(me = authRepository.session.value?.user))
    val uiState = _uiState.asStateFlow()

    init {
        load()
        viewModelScope.launch {
            pulseSocket.here.collect { here ->
                _uiState.update { it.copy(online = it.online + here) }
            }
        }
        viewModelScope.launch {
            pulseSocket.pulses.collect { from ->
                _uiState.update { it.copy(pulsedBack = from.id) }
                delay(4000)
                _uiState.update { if (it.pulsedBack == from.id) it.copy(pulsedBack = null) else it }
            }
        }
        viewModelScope.launch {
            authRepository.session.collect { session ->
                _uiState.update { it.copy(me = session?.user) }
            }
        }
    }

    fun pulse(friend: OrbitFriend) {
        pulseSocket.pulse(friend.friendId)
        viewModelScope.launch {
            _uiState.update {
                it.copy(pulsing = friend.friendId, toast = "pulse sent to ${friend.name.substringBefore(" ")}")
            }
            delay(1200)
            _uiState.update { it.copy(pulsing = null) }
        }
    }

    fun refreshIncoming() {
        viewModelScope.launch {
            feedRepository.getFeed().onSuccess { entries -> _uiState.update { it.copy(incoming = entries.size) } }
        }
    }

    fun clearToast() {
        _uiState.update { it.copy(toast = null) }
    }

    fun load() {
        viewModelScope.launch {
            if (_uiState.value.friends == null) {
                _uiState.update { it.copy(error = null) }
            }

            val orbit = async { friendRepository.getOrbit() }
            val friends = async { friendRepository.getFriends() }
            val feed = async { feedRepository.getFeed() }

            orbit.await()
                .onSuccess { list -> _uiState.update { it.copy(friends = list, error = null) } }
                .onFailure { e -> _uiState.update { it.copy(error = e.userMessage()) } }

            friends.await().onSuccess { response ->
                _uiState.update { state ->
                    state.copy(online = response.friends.filter { it.hereNow }.map { it.id }.toSet())
                }
            }

            feed.await().onSuccess { entries ->
                _uiState.update { it.copy(incoming = entries.size) }
            }
        }
    }
}
