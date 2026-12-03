package com.appdev.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.Friend
import com.appdev.app.data.model.FriendsResponse
import com.appdev.app.ui.components.Avatar
import com.appdev.app.ui.components.ErrorStateView
import com.appdev.app.ui.components.FriendRow
import com.appdev.app.ui.components.LoadingView
import com.appdev.app.ui.components.OrbitTextField
import com.appdev.app.ui.components.ScreenTitle
import com.appdev.app.ui.components.SectionLabel
import com.appdev.app.ui.theme.Mint
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.viewmodel.FriendsUiState
import com.appdev.app.viewmodel.FriendsViewModel

@Composable
fun FriendsScreen(
    onFriendClick: (Int) -> Unit,
    friendsViewModel: FriendsViewModel = hiltViewModel()
) {
    val uiState by friendsViewModel.uiState.collectAsStateWithLifecycle()

    FriendsScreenContent(
        uiState = uiState,
        onQueryChange = friendsViewModel::setQuery,
        onRetry = friendsViewModel::load,
        onFriendClick = { onFriendClick(it.id) },
        onMessage = {},
        onCall = {}
    )
}

@Composable
private fun FriendsScreenContent(
    uiState: FriendsUiState,
    onQueryChange: (String) -> Unit,
    onRetry: () -> Unit,
    onFriendClick: (Friend) -> Unit,
    onMessage: (Friend) -> Unit,
    onCall: (Friend) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
            .padding(horizontal = Padding.screen)
    ) {
        ScreenTitle("friends")
        OrbitTextField(
            value = uiState.query,
            onValueChange = onQueryChange,
            placeholder = "find by name or @handle"
        )

        when {
            uiState.friends != null -> LazyColumn(
                contentPadding = PaddingValues(top = Padding.section, bottom = Padding.navClearance),
                verticalArrangement = Arrangement.spacedBy(Padding.small)
            ) {
                if (uiState.hereNow.isNotEmpty()) {
                    item { SectionLabel("here now") }
                    item {
                        LazyRow(horizontalArrangement = Arrangement.spacedBy(Padding.large)) {
                            items(uiState.hereNow, key = { it.id }) { friend ->
                                HereNow(friend = friend, onClick = { onFriendClick(friend) })
                            }
                        }
                    }
                }

                item { SectionLabel("all friends", modifier = Modifier.padding(top = Padding.medium)) }
                if (uiState.all.isEmpty()) {
                    item {
                        Text(
                            text = if (uiState.query.isBlank()) "no friends in orbit yet" else "no one matches that",
                            style = MaterialTheme.typography.bodyLarge,
                            color = TextMuted
                        )
                    }
                }
                items(uiState.all, key = { it.id }) { friend ->
                    FriendRow(
                        friend = friend,
                        onClick = { onFriendClick(friend) },
                        onMessage = { onMessage(friend) },
                        onCall = { onCall(friend) }
                    )
                }
            }

            uiState.error != null -> ErrorStateView(message = uiState.error, onRetry = onRetry)
            else -> LoadingView()
        }
    }
}

@Composable
private fun HereNow(friend: Friend, onClick: () -> Unit) {
    Column(
        modifier = Modifier.clickable(onClick = onClick),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Avatar(name = friend.name, url = friend.avatarUrl, size = 64.dp)
        Row(
            modifier = Modifier.padding(top = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            Box(
                modifier = Modifier
                    .size(8.dp)
                    .clip(CircleShape)
                    .background(Mint)
            )
            Text(text = firstName(friend.name), style = MaterialTheme.typography.bodyLarge)
        }
    }
}

@Preview
@Composable
private fun FriendsScreenPreview() {
    OrbitTheme {
        FriendsScreenContent(
            uiState = FriendsUiState(
                friends = FriendsResponse(
                    friends = listOf(
                        Friend(id = 2, name = "Sam Rivera", username = "sam", signalDays = 1, hereNow = true),
                        Friend(id = 3, name = "Dani Bell", username = "dani", signalDays = 6)
                    )
                )
            ),
            onQueryChange = {},
            onRetry = {},
            onFriendClick = {},
            onMessage = {},
            onCall = {}
        )
    }
}
