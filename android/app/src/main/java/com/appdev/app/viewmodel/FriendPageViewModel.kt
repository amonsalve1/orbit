package com.appdev.app.viewmodel

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.navigation.toRoute
import com.appdev.app.data.model.FriendPage
import com.appdev.app.data.model.Mood
import com.appdev.app.data.repository.FriendRepository
import com.appdev.app.ui.navigation.Screen
import com.appdev.app.util.localTime
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class FriendPageUiState(
    val page: FriendPage? = null,
    val flipped: Boolean = false,
    val error: String? = null
) {
    val mood: Mood
        get() = Mood.from(page?.mood)

    val detailText: String
        get() = listOfNotNull("feeling ${mood.label}", localTime(page?.timezone), page?.city).joinToString(", ")
}

@HiltViewModel
class FriendPageViewModel @Inject constructor(
    savedStateHandle: SavedStateHandle,
    private val friendRepository: FriendRepository
) : ViewModel() {
    private val friendId = savedStateHandle.toRoute<Screen.FriendPage>().friendId

    private val _uiState = MutableStateFlow(FriendPageUiState())
    val uiState = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        viewModelScope.launch {
            if (_uiState.value.page == null) {
                _uiState.update { it.copy(error = null) }
            }

            friendRepository.getFriendPage(friendId)
                .onSuccess { page -> _uiState.update { it.copy(page = page, error = null) } }
                .onFailure { e -> _uiState.update { it.copy(error = e.userMessage()) } }
        }
    }

    fun flip() {
        _uiState.update { it.copy(flipped = !it.flipped) }
    }
}
