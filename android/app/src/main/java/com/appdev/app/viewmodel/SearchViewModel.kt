package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.CatalogItem
import com.appdev.app.data.model.FeedEntry
import com.appdev.app.data.model.SearchKind
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.data.repository.FeedRepository
import com.appdev.app.data.repository.ShelfRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.FlowPreview
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.debounce
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import retrofit2.HttpException
import javax.inject.Inject

sealed class SearchResults {
    data object Idle : SearchResults()
    data object Loading : SearchResults()
    data class Found(val items: List<CatalogItem>) : SearchResults()
    data object Nothing : SearchResults()
    data object Unavailable : SearchResults()
    data class Failed(val message: String) : SearchResults()
}

sealed class SearchTarget {
    data class Send(val friendId: Int, val name: String) : SearchTarget()
    data object Add : SearchTarget()
}

data class SearchUiState(
    val kind: SearchKind = SearchKind.MUSIC,
    val query: String = "",
    val shelf: List<ShelfItem> = emptyList(),
    val friendsInto: List<FeedEntry> = emptyList(),
    val results: SearchResults = SearchResults.Idle,
    val picked: CatalogItem? = null,
    val note: String = "",
    val isSubmitting: Boolean = false,
    val error: String? = null
) {
    val myShelf: List<ShelfItem>
        get() = shelf.filter { it.item.kind == kind.value }

    val friendsShelf: List<FeedEntry>
        get() = friendsInto.filter { it.item?.item?.kind == kind.value }
}

@OptIn(FlowPreview::class)
@HiltViewModel
class SearchViewModel @Inject constructor(
    private val shelfRepository: ShelfRepository,
    private val feedRepository: FeedRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(SearchUiState())
    val uiState = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            _uiState
                .map { it.query.trim() to it.kind }
                .distinctUntilChanged()
                .debounce(300)
                .collectLatest { (query, kind) ->
                    if (query.length < 2) {
                        _uiState.update { it.copy(results = SearchResults.Idle) }
                        return@collectLatest
                    }
                    _uiState.update { it.copy(results = SearchResults.Loading) }
                    val results = shelfRepository.search(kind, query).fold(
                        onSuccess = { if (it.isEmpty()) SearchResults.Nothing else SearchResults.Found(it) },
                        onFailure = { e ->
                            if ((e as? HttpException)?.code() == 503) SearchResults.Unavailable
                            else SearchResults.Failed(e.userMessage())
                        }
                    )
                    _uiState.update { it.copy(results = results) }
                }
        }
        viewModelScope.launch {
            shelfRepository.getShelf().onSuccess { items -> _uiState.update { it.copy(shelf = items) } }
        }
        viewModelScope.launch {
            feedRepository.getFeed().onSuccess { feed ->
                _uiState.update { it.copy(friendsInto = feed.filter { entry -> entry.kind == "item" }) }
            }
        }
    }

    fun pick(item: CatalogItem?) = _uiState.update { it.copy(picked = item, error = null) }

    fun setNote(note: String) = _uiState.update { it.copy(note = note) }

    fun submit(target: SearchTarget, onDone: () -> Unit) {
        val item = _uiState.value.picked ?: return
        if (_uiState.value.isSubmitting) return

        viewModelScope.launch {
            _uiState.update { it.copy(isSubmitting = true, error = null) }
            val result = when (target) {
                is SearchTarget.Send -> shelfRepository.send(target.friendId, item.id, _uiState.value.note.trim())
                SearchTarget.Add -> shelfRepository.addToShelf(item.id, SearchKind.from(item.kind).layer)
            }
            result
                .onSuccess {
                    _uiState.update { it.copy(isSubmitting = false, picked = null, note = "") }
                    onDone()
                }
                .onFailure { e -> _uiState.update { it.copy(isSubmitting = false, error = e.userMessage()) } }
        }
    }

    fun setKind(kind: SearchKind) = _uiState.update { it.copy(kind = kind) }

    fun setQuery(query: String) = _uiState.update { it.copy(query = query) }
}
