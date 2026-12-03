package com.appdev.app.viewmodel

import androidx.lifecycle.SavedStateHandle
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import androidx.navigation.toRoute
import com.appdev.app.data.model.FriendPage
import com.appdev.app.data.model.Mood
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.data.repository.FriendRepository
import com.appdev.app.ui.navigation.Screen
import com.appdev.app.util.daysAgo
import com.appdev.app.util.firstName
import com.appdev.app.util.localTime
import com.appdev.app.util.shortDate
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

sealed class FriendSheet {
    data object Log : FriendSheet()
    data object Question : FriendSheet()
    data object Send : FriendSheet()
    data class Reply(val shelfItem: ShelfItem) : FriendSheet()
    data object Plan : FriendSheet()
}

data class FriendPageUiState(
    val page: FriendPage? = null,
    val flipped: Boolean = false,
    val showMoons: Boolean = false,
    val sheet: FriendSheet? = null,
    val error: String? = null
) {
    val mood: Mood
        get() = Mood.from(page?.mood)

    val firstName: String
        get() = page?.name?.let(::firstName).orEmpty()

    val sendText: String
        get() {
            val page = page ?: return ""
            val mine = page.sends.firstOrNull { it.receiver.id == page.id } ?: return "nothing sent yet"
            return when (val verdict = mine.verdict) {
                null -> "${mine.item.title}, in transit"
                else -> "${mine.item.title}, $verdict"
            }
        }

    val contactText: String
        get() = daysAgo(page?.signalDays)

    val homeText: String
        get() = page?.overlap?.let { "${shortDate(it.start)} to ${shortDate(it.end)}" } ?: "no overlap yet"

    val youBoth: List<ShelfItem>
        get() = page?.shelf.orEmpty().filter { it.youBoth == true }.take(3)

    val questionText: String
        get() {
            val question = page?.question ?: return ""
            return if (question.mine == null) "answer to see ${firstName.lowercase()}'s response" else question.text
        }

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

    fun showSheet(sheet: FriendSheet?) {
        _uiState.update { it.copy(sheet = sheet) }
    }

    fun onSheetDone() {
        _uiState.update { it.copy(sheet = null) }
        load()
    }

    fun toggleMoons() {
        _uiState.update { it.copy(showMoons = !it.showMoons) }
    }

    fun flip() {
        _uiState.update { it.copy(flipped = !it.flipped) }
    }
}
