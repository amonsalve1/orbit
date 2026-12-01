package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.FeedEntry
import com.appdev.app.data.model.SearchKind
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.data.repository.FeedRepository
import com.appdev.app.data.repository.ShelfRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import javax.inject.Inject

data class SearchUiState(
    val kind: SearchKind = SearchKind.MUSIC,
    val query: String = "",
    val shelf: List<ShelfItem> = emptyList(),
    val friendsInto: List<FeedEntry> = emptyList()
) {
    val myShelf: List<ShelfItem>
        get() = shelf.filter { it.item.kind == kind.value }

    val friendsShelf: List<FeedEntry>
        get() = friendsInto.filter { it.item?.item?.kind == kind.value }
}

@HiltViewModel
class SearchViewModel @Inject constructor(
    private val shelfRepository: ShelfRepository,
    private val feedRepository: FeedRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(SearchUiState())
    val uiState = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            shelfRepository.getShelf().onSuccess { items -> _uiState.update { it.copy(shelf = items) } }
        }
        viewModelScope.launch {
            feedRepository.getFeed().onSuccess { feed ->
                _uiState.update { it.copy(friendsInto = feed.filter { entry -> entry.kind == "item" }) }
            }
        }
    }

    fun setKind(kind: SearchKind) = _uiState.update { it.copy(kind = kind) }

    fun setQuery(query: String) = _uiState.update { it.copy(query = query) }
}
