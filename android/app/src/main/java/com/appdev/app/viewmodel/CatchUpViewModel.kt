package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.FeedEntry
import com.appdev.app.data.repository.FeedRepository
import com.appdev.app.data.repository.ShelfRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class CatchUpUiState(
    val feed: List<FeedEntry>? = null,
    val reply: String = "",
    val toast: String? = null,
    val error: String? = null
)

@HiltViewModel
class CatchUpViewModel @Inject constructor(
    private val feedRepository: FeedRepository,
    private val shelfRepository: ShelfRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(CatchUpUiState())
    val uiState = _uiState.asStateFlow()

    init {
        load()
    }

    fun setReply(text: String) = _uiState.update { it.copy(reply = text) }

    fun clearToast() = _uiState.update { it.copy(toast = null) }

    fun sendReply(entry: FeedEntry) {
        val itemId = entry.item?.id ?: return
        val text = _uiState.value.reply.trim()
        if (text.isEmpty()) return

        viewModelScope.launch {
            shelfRepository.reply(itemId, text)
                .onSuccess {
                    _uiState.update { it.copy(reply = "", toast = "sent to ${entry.from?.name?.substringBefore(" ")?.lowercase()}") }
                }
                .onFailure { e -> _uiState.update { it.copy(toast = e.userMessage()) } }
        }
    }

    fun markSeen(onDone: () -> Unit) {
        viewModelScope.launch {
            feedRepository.markSeen()
            onDone()
        }
    }

    fun load() {
        viewModelScope.launch {
            feedRepository.getFeed()
                .onSuccess { feed -> _uiState.update { it.copy(feed = feed, error = null) } }
                .onFailure { e -> _uiState.update { it.copy(error = e.userMessage()) } }
        }
    }
}
