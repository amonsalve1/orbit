package com.appdev.app.ui.components

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Search
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.CatalogItem
import com.appdev.app.data.model.SearchKind
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.util.timeAgo
import com.appdev.app.viewmodel.SearchResults
import com.appdev.app.viewmodel.SearchTarget
import com.appdev.app.viewmodel.SearchViewModel

@Composable
fun SearchSheet(
    title: String,
    target: SearchTarget,
    onDismiss: () -> Unit,
    onDone: () -> Unit,
    searchViewModel: SearchViewModel = hiltViewModel()
) {
    val uiState by searchViewModel.uiState.collectAsStateWithLifecycle()
    val onPick: (CatalogItem) -> Unit = searchViewModel::pick

    OrbitSheet(onDismiss = onDismiss) {
        uiState.picked?.let { item ->
            val sending = target is SearchTarget.Send
            ConfirmPick(
                title = title,
                item = item,
                sending = sending,
                note = uiState.note,
                onNoteChange = searchViewModel::setNote,
                action = when (target) {
                    is SearchTarget.Send -> "send to ${target.name.lowercase()}"
                    SearchTarget.Add -> "add to ${SearchKind.from(item.kind).layer}"
                },
                enabled = !uiState.isSubmitting,
                error = uiState.error,
                onBack = { searchViewModel.pick(null) },
                onConfirm = { searchViewModel.submit(target, onDone) }
            )
            return@OrbitSheet
        }

        Column(
            modifier = Modifier
                .heightIn(min = 560.dp)
                .verticalScroll(rememberScrollState()),
            verticalArrangement = Arrangement.spacedBy(Padding.medium)
        ) {
            SectionLabel(title)

            OrbitTextField(
                value = uiState.query,
                onValueChange = searchViewModel::setQuery,
                placeholder = "search ${uiState.kind.value}",
                leading = { Icon(Icons.Outlined.Search, contentDescription = null, tint = TextMuted) },
                trailing = {
                    if (uiState.query.isNotEmpty()) {
                        Text(
                            text = "x",
                            style = MaterialTheme.typography.bodyLarge,
                            color = TextMuted,
                            modifier = Modifier.clickable { searchViewModel.setQuery("") }
                        )
                    }
                }
            )

            KindTabs(selected = uiState.kind, onSelect = searchViewModel::setKind)

            if (uiState.results != SearchResults.Idle) {
                SearchResultsList(
                    results = uiState.results,
                    query = uiState.query.trim(),
                    kind = uiState.kind,
                    onPick = onPick
                )
                return@Column
            }

            if (uiState.myShelf.isNotEmpty()) {
                SectionLabel("on your shelf", modifier = Modifier.padding(top = Padding.small))
                LazyRow(horizontalArrangement = Arrangement.spacedBy(Padding.medium)) {
                    items(uiState.myShelf, key = { it.id }) { shelfItem ->
                        Column(
                            modifier = Modifier
                                .width(78.dp)
                                .clickable { onPick(shelfItem.item) }
                        ) {
                            Cover(item = shelfItem.item, width = 78.dp)
                            Text(
                                text = shelfItem.item.title,
                                style = MaterialTheme.typography.bodyMedium,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                                modifier = Modifier.padding(top = 6.dp)
                            )
                        }
                    }
                }
            }

            if (uiState.friendsShelf.isNotEmpty()) {
                SectionLabel("your friends are into", modifier = Modifier.padding(top = Padding.small))
                uiState.friendsShelf.forEach { entry ->
                    val item = entry.item?.item ?: return@forEach
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { onPick(item) },
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(Padding.medium)
                    ) {
                        Cover(item = item, width = 54.dp)
                        Column {
                            Text(text = item.title, style = MaterialTheme.typography.titleMedium)
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                entry.user?.let { Avatar(user = it, size = 18.dp) }
                                Text(
                                    text = "${entry.user?.name?.let(::firstName).orEmpty()} added this, ${timeAgo(entry.timestamp)}",
                                    style = MaterialTheme.typography.bodyMedium,
                                    color = TextMuted
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}
