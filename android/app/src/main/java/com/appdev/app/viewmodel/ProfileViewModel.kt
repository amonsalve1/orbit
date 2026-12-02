package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.Mood
import com.appdev.app.data.model.Ring
import com.appdev.app.data.model.User
import com.appdev.app.data.model.ring
import com.appdev.app.data.repository.AuthRepository
import com.appdev.app.data.repository.FriendRepository
import com.appdev.app.data.repository.ProfileRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

sealed class ProfileSheet {
    data object Mood : ProfileSheet()
}

data class ProfileUiState(
    val user: User? = null,
    val sheet: ProfileSheet? = null,
    val friendCount: Int = 0,
    val fadingCount: Int = 0
) {
    val mood: Mood
        get() = Mood.from(user?.mood)

    val aboutText: String
        get() = listOfNotNull(
            user?.college,
            "$friendCount friends",
            if (fadingCount > 0) "$fadingCount fading" else null
        ).joinToString(", ")
}

@HiltViewModel
class ProfileViewModel @Inject constructor(
    private val authRepository: AuthRepository,
    private val profileRepository: ProfileRepository,
    private val friendRepository: FriendRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(ProfileUiState(user = authRepository.session.value?.user))
    val uiState = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            authRepository.session.collect { session -> _uiState.update { it.copy(user = session?.user) } }
        }
        load()
    }

    fun load() {
        viewModelScope.launch { profileRepository.refreshMe() }
        viewModelScope.launch {
            friendRepository.getOrbit().onSuccess { friends ->
                _uiState.update {
                    it.copy(friendCount = friends.size, fadingCount = friends.count { f -> f.ring == Ring.OUTER })
                }
            }
        }
    }

    fun showSheet(sheet: ProfileSheet?) {
        _uiState.update { it.copy(sheet = sheet) }
    }

    fun logOut() {
        authRepository.logOut()
    }
}
