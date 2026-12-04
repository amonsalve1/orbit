package com.appdev.app.viewmodel

import android.net.Uri
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.Mood
import com.appdev.app.data.model.Ring
import com.appdev.app.data.model.Send
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.data.model.User
import com.appdev.app.data.model.ring
import com.appdev.app.data.repository.AuthRepository
import com.appdev.app.data.repository.FeedRepository
import com.appdev.app.data.repository.FriendRepository
import com.appdev.app.data.repository.PlanRepository
import com.appdev.app.data.repository.ProfileRepository
import com.appdev.app.data.repository.ShelfRepository
import com.appdev.app.util.shortDate
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.time.LocalDate
import javax.inject.Inject

sealed class ProfileSheet {
    data object Mood : ProfileSheet()
    data object Add : ProfileSheet()
    data class Capsule(val send: Send) : ProfileSheet()
}

data class ProfileUiState(
    val user: User? = null,
    val sheet: ProfileSheet? = null,
    val friendCount: Int = 0,
    val fadingCount: Int = 0,
    val shelf: List<ShelfItem> = emptyList(),
    val homeStart: String? = null,
    val toast: String? = null,
    val capsule: Send? = null
) {
    val layers: List<Pair<String, List<ShelfItem>>>
        get() = listOf("listening", "playing", "watching", "reading")
            .map { layer -> layer to shelf.filter { it.shelf == layer } }
            .filter { it.second.isNotEmpty() }

    val mood: Mood
        get() = Mood.from(user?.mood)

    val aboutText: String
        get() = listOfNotNull(
            user?.college,
            homeStart?.let { "home ${shortDate(it)}" },
            "$friendCount friends",
            if (fadingCount > 0) "$fadingCount fading" else null
        ).joinToString(", ")
}

@HiltViewModel
class ProfileViewModel @Inject constructor(
    private val authRepository: AuthRepository,
    private val profileRepository: ProfileRepository,
    private val friendRepository: FriendRepository,
    private val shelfRepository: ShelfRepository,
    private val feedRepository: FeedRepository,
    private val planRepository: PlanRepository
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
            planRepository.getHomeDates().onSuccess { dates ->
                val today = LocalDate.now().toString()
                val next = dates.filter { it.endDate >= today }.minByOrNull { it.startDate }
                _uiState.update { it.copy(homeStart = next?.startDate) }
            }
        }
        viewModelScope.launch {
            feedRepository.getFeed().onSuccess { feed ->
                val capsule = feed.mapNotNull { it.send }.firstOrNull { it.verdict == null }
                _uiState.update { it.copy(capsule = capsule) }
            }
        }
        viewModelScope.launch {
            shelfRepository.getShelf().onSuccess { items -> _uiState.update { it.copy(shelf = items) } }
        }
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

    fun uploadPhoto(uri: Uri) {
        viewModelScope.launch {
            profileRepository.uploadPhoto(uri)
                .onSuccess { _uiState.update { it.copy(toast = "photo updated") } }
                .onFailure { e -> _uiState.update { it.copy(toast = e.userMessage()) } }
        }
    }

    fun clearToast() {
        _uiState.update { it.copy(toast = null) }
    }

    fun closeCapsule() {
        showSheet(null)
        load()
    }

    fun onAdded() {
        showSheet(null)
        load()
    }

    fun logOut() {
        authRepository.logOut()
    }
}
