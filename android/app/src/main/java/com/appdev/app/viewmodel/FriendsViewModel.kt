package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.Friend
import com.appdev.app.data.model.FriendsResponse
import com.appdev.app.data.repository.FriendRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class FriendsUiState(
    val friends: FriendsResponse? = null,
    val query: String = "",
    val error: String? = null
) {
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
    private val friendRepository: FriendRepository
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
    }

    fun setQuery(query: String) = _uiState.update { it.copy(query = query) }
}
