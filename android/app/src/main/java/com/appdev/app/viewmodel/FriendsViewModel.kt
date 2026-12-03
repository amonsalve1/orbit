package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.CheckInMethod
import com.appdev.app.data.model.FeedEntry
import com.appdev.app.data.model.Friend
import com.appdev.app.data.model.FriendRequest
import com.appdev.app.data.model.FriendsResponse
import com.appdev.app.data.repository.FeedRepository
import com.appdev.app.data.repository.FriendRepository
import com.appdev.app.util.firstName
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class FriendsUiState(
    val friends: FriendsResponse? = null,
    val feed: List<FeedEntry> = emptyList(),
    val query: String = "",
    val toRemove: Friend? = null,
    val toast: String? = null,
    val error: String? = null
) {
    val requests: List<FriendRequest>
        get() = friends?.requests.orEmpty()

    val handle: String?
        get() {
            val q = query.trim().removePrefix("@")
            return if (query.trim().startsWith("@") && q.isNotEmpty() && all.isEmpty()) q else null
        }

    private val matches: List<Friend>
        get() {
            val q = query.trim().removePrefix("@").lowercase()
            val all = friends?.friends.orEmpty()
            if (q.isEmpty()) return all
            return all.filter { it.name.lowercase().contains(q) || it.username.lowercase().contains(q) }
        }

    val hereNow: List<Friend>
        get() = matches.filter { it.hereNow }

    val all: List<Friend>
        get() = matches.sortedBy { it.signalDays ?: Int.MAX_VALUE }
}

@HiltViewModel
class FriendsViewModel @Inject constructor(
    private val friendRepository: FriendRepository,
    private val feedRepository: FeedRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(FriendsUiState())
    val uiState = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        viewModelScope.launch {
            if (_uiState.value.friends == null) {
                _uiState.update { it.copy(error = null) }
            }
            friendRepository.getFriends()
                .onSuccess { friends -> _uiState.update { it.copy(friends = friends, error = null) } }
                .onFailure { e -> _uiState.update { it.copy(error = e.userMessage()) } }
        }
        viewModelScope.launch {
            feedRepository.getFeed().onSuccess { feed -> _uiState.update { it.copy(feed = feed.take(5)) } }
        }
    }

    fun quickLog(friend: Friend, how: CheckInMethod) {
        viewModelScope.launch {
            friendRepository.checkIn(friend.id, how)
                .onSuccess {
                    _uiState.update { it.copy(toast = "logged a ${how.label} with ${firstName(friend.name).lowercase()}") }
                    load()
                }
                .onFailure { e -> _uiState.update { it.copy(toast = e.userMessage()) } }
        }
    }

    fun answer(request: FriendRequest, accepted: Boolean) {
        viewModelScope.launch {
            friendRepository.answerFriendRequest(request.id, accepted)
                .onSuccess { load() }
                .onFailure { e -> _uiState.update { it.copy(toast = e.userMessage()) } }
        }
    }

    fun add(username: String) {
        viewModelScope.launch {
            friendRepository.sendFriendRequest(username)
                .onSuccess { _uiState.update { it.copy(query = "", toast = "request sent to @$username") } }
                .onFailure { e -> _uiState.update { it.copy(toast = e.userMessage()) } }
        }
    }

    fun confirmRemove(friend: Friend?) = _uiState.update { it.copy(toRemove = friend) }

    fun remove(friend: Friend) {
        _uiState.update { it.copy(toRemove = null) }
        viewModelScope.launch {
            friendRepository.removeFriend(friend.id)
                .onSuccess { load() }
                .onFailure { e -> _uiState.update { it.copy(toast = e.userMessage()) } }
        }
    }

    fun clearToast() = _uiState.update { it.copy(toast = null) }

    fun setQuery(query: String) = _uiState.update { it.copy(query = query) }
}
