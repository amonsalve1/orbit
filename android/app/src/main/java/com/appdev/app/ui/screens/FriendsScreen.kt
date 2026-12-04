package com.appdev.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material3.AlertDialog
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
import com.appdev.app.data.model.CheckInMethod
import com.appdev.app.data.model.FeedEntry
import com.appdev.app.data.model.Friend
import com.appdev.app.data.model.FriendRequest
import com.appdev.app.data.model.FriendsResponse
import com.appdev.app.ui.components.Avatar
import com.appdev.app.ui.components.ErrorStateView
import com.appdev.app.ui.components.FriendRow
import com.appdev.app.ui.components.GlassCard
import com.appdev.app.ui.components.IconCircleButton
import com.appdev.app.ui.components.LoadingView
import com.appdev.app.ui.components.MoonBall
import com.appdev.app.ui.components.OrbitTextField
import com.appdev.app.ui.components.PrimaryButton
import com.appdev.app.ui.components.ScreenTitle
import com.appdev.app.ui.components.SecondaryButton
import com.appdev.app.ui.components.SectionLabel
import com.appdev.app.ui.components.Toast
import com.appdev.app.ui.theme.Mint
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Sheet
import com.appdev.app.ui.theme.Sizes
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.describe
import com.appdev.app.util.firstName
import com.appdev.app.util.layerColor
import com.appdev.app.util.layerFor
import com.appdev.app.util.timeAgo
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
        onMessage = { friendsViewModel.quickLog(it, CheckInMethod.TEXT) },
        onCall = { friendsViewModel.quickLog(it, CheckInMethod.CALL) },
        onAnswer = friendsViewModel::answer,
        onAdd = friendsViewModel::add,
        onRemove = friendsViewModel::confirmRemove,
        onOpenUser = onFriendClick
    )

    uiState.toRemove?.let { friend ->
        AlertDialog(
            onDismissRequest = { friendsViewModel.confirmRemove(null) },
            containerColor = Sheet,
            text = { Text("remove ${firstName(friend.name)} from your orbit?", style = MaterialTheme.typography.bodyLarge) },
            confirmButton = { SecondaryButton(text = "remove", onClick = { friendsViewModel.remove(friend) }) },
            dismissButton = { SecondaryButton(text = "keep", onClick = { friendsViewModel.confirmRemove(null) }) }
        )
    }

    Box(modifier = Modifier.fillMaxSize().statusBarsPadding()) {
        Toast(
            message = uiState.toast,
            onDone = friendsViewModel::clearToast,
            modifier = Modifier
                .align(Alignment.TopCenter)
                .padding(top = Padding.small)
        )
    }
}

@Composable
private fun FriendsScreenContent(
    uiState: FriendsUiState,
    onQueryChange: (String) -> Unit,
    onRetry: () -> Unit,
    onFriendClick: (Friend) -> Unit,
    onMessage: (Friend) -> Unit,
    onCall: (Friend) -> Unit,
    onAnswer: (FriendRequest, Boolean) -> Unit,
    onAdd: (String) -> Unit,
    onRemove: (Friend) -> Unit,
    onOpenUser: (Int) -> Unit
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
                modifier = Modifier.navigationBarsPadding(),
                contentPadding = PaddingValues(top = Padding.section, bottom = Padding.navClearance),
                verticalArrangement = Arrangement.spacedBy(Padding.small)
            ) {
                uiState.handle?.let { handle ->
                    item {
                        GlassCard {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(
                                    text = "@$handle isn't in your orbit",
                                    style = MaterialTheme.typography.bodyLarge,
                                    modifier = Modifier.weight(1f)
                                )
                                PrimaryButton(text = "add", onClick = { onAdd(handle) })
                            }
                        }
                    }
                }

                if (uiState.requests.isNotEmpty()) {
                    item { SectionLabel("friend request", color = Mint) }
                    items(uiState.requests, key = { "request-${it.id}" }) { request ->
                        RequestCard(request = request, onAnswer = { onAnswer(request, it) })
                    }
                }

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

                if (uiState.feed.isNotEmpty()) {
                    item { SectionLabel("new", modifier = Modifier.padding(top = Padding.medium)) }
                    items(uiState.feed, key = { "${it.kind}-${it.timestamp}" }) { entry ->
                        FeedCard(entry = entry, onClick = { entry.from?.let { onOpenUser(it.id) } })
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
                        onCall = { onCall(friend) },
                        onLongClick = { onRemove(friend) }
                    )
                }
            }

            uiState.error != null -> ErrorStateView(message = uiState.error, onRetry = onRetry)
            else -> LoadingView()
        }
    }
}

@Composable
private fun FeedCard(entry: FeedEntry, onClick: () -> Unit) {
    val from = entry.from ?: return
    val layer = layerFor(entry.item?.item?.kind ?: entry.send?.item?.kind.orEmpty())
    GlassCard(modifier = Modifier.clickable(onClick = onClick)) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Padding.medium)
        ) {
            Avatar(user = from, size = Sizes.avatar)
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = "${firstName(from.name)}, ${timeAgo(entry.timestamp).removeSuffix(" ago")}",
                    style = MaterialTheme.typography.titleMedium
                )
                Text(text = entry.describe(), style = MaterialTheme.typography.bodyMedium, color = TextMuted, maxLines = 2)
            }
            MoonBall(color = layerColor(layer), size = 26.dp)
        }
    }
}

@Composable
private fun RequestCard(request: FriendRequest, onAnswer: (Boolean) -> Unit) {
    GlassCard {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Padding.medium)
        ) {
            Avatar(user = request.sender, size = Sizes.avatar)
            Column(modifier = Modifier.weight(1f)) {
                Text(text = request.sender.name, style = MaterialTheme.typography.titleMedium)
                Text(text = "@${request.sender.username}", style = MaterialTheme.typography.bodyMedium, color = TextMuted)
            }
            PrimaryButton(text = "accept", onClick = { onAnswer(true) })
            IconCircleButton(icon = Icons.Outlined.Close, contentDescription = "dismiss", onClick = { onAnswer(false) })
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
            onCall = {},
            onAnswer = { _, _ -> },
            onAdd = {},
            onRemove = {},
            onOpenUser = {}
        )
    }
}
