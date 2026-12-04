package com.appdev.app.ui.screens

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Sensors
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.LifecycleResumeEffect
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.OrbitFriend
import com.appdev.app.ui.components.EmptyStateView
import com.appdev.app.ui.components.ErrorStateView
import com.appdev.app.ui.components.GlassCard
import com.appdev.app.ui.components.IconCircleButton
import com.appdev.app.ui.components.IncomingButton
import com.appdev.app.ui.components.LoadingView
import com.appdev.app.ui.components.OrbitMap
import com.appdev.app.ui.components.ScreenTitle
import com.appdev.app.ui.components.SectionLabel
import com.appdev.app.ui.components.Toast
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Peach
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.viewmodel.SystemUiState
import com.appdev.app.viewmodel.SystemViewModel

@Composable
fun SystemScreen(
    onFriendClick: (Int) -> Unit,
    onYouClick: () -> Unit,
    onIncomingClick: () -> Unit,
    systemViewModel: SystemViewModel = hiltViewModel()
) {
    val uiState by systemViewModel.uiState.collectAsStateWithLifecycle()

    LifecycleResumeEffect(Unit) {
        systemViewModel.refreshIncoming()
        onPauseOrDispose {}
    }

    SystemScreenContent(
        uiState = uiState,
        onRetry = systemViewModel::load,
        onFriendClick = { onFriendClick(it.friendId) },
        onFriendHold = systemViewModel::pulse,
        onYouClick = onYouClick,
        onIncomingClick = onIncomingClick
    )

    Box(modifier = Modifier.fillMaxSize().statusBarsPadding()) {
        Toast(
            message = uiState.toast,
            onDone = systemViewModel::clearToast,
            modifier = Modifier
                .align(Alignment.TopCenter)
                .padding(top = Padding.small)
        )
    }
}

@Composable
private fun SystemScreenContent(
    uiState: SystemUiState,
    onRetry: () -> Unit,
    onFriendClick: (OrbitFriend) -> Unit,
    onFriendHold: (OrbitFriend) -> Unit,
    onYouClick: () -> Unit,
    onIncomingClick: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
            .padding(horizontal = Padding.screen)
    ) {
        ScreenTitle("orbit")

        uiState.fading?.let { friend ->
            FadingBanner(
                friend = friend,
                onOpen = { onFriendClick(friend) },
                onPulse = { onFriendHold(friend) }
            )
        }

        Box(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth()
        ) {
            when {
                uiState.friends?.isEmpty() == true -> {
                    EmptyStateView(message = "add friends to fill your orbit")
                }

                uiState.friends != null -> {
                    OrbitMap(
                        uiState = uiState,
                        onFriendClick = onFriendClick,
                        onFriendHold = onFriendHold,
                        onYouClick = onYouClick
                    )
                }

                uiState.error != null -> ErrorStateView(message = uiState.error, onRetry = onRetry)
                else -> LoadingView()
            }
        }

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .navigationBarsPadding()
                .padding(bottom = Padding.navClearance),
            verticalAlignment = Alignment.Bottom
        ) {
            Text(
                text = "tap a friend to open.\nhold to pulse.",
                style = MaterialTheme.typography.bodyLarge,
                color = TextMuted,
                modifier = Modifier.weight(1f)
            )
            IncomingButton(count = uiState.incoming, onClick = onIncomingClick)
        }
    }
}

@Composable
private fun FadingBanner(friend: OrbitFriend, onOpen: () -> Unit, onPulse: () -> Unit) {
    GlassCard(borderColor = Peach.copy(alpha = 0.6f)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(
                modifier = Modifier
                    .weight(1f)
                    .clickable(onClick = onOpen)
            ) {
                SectionLabel("signal fading", color = Peach)
                Text(
                    text = "${friend.name.substringBefore(" ")}, ${friend.daysSince} days since last contact",
                    style = MaterialTheme.typography.bodyLarge,
                    modifier = Modifier.padding(top = 4.dp)
                )
            }
            IconCircleButton(
                icon = Icons.Outlined.Sensors,
                contentDescription = "pulse ${friend.name}",
                onClick = onPulse,
                tint = Peach,
                borderColor = Peach.copy(alpha = 0.7f)
            )
        }
    }
}

@Preview
@Composable
private fun SystemScreenPreview() {
    OrbitTheme {
        SystemScreenContent(
            uiState = SystemUiState(
                friends = listOf(
                    OrbitFriend(1, 2, "Maya Ong", "maya", "happy", daysSince = 1),
                    OrbitFriend(5, 6, "Jo Lee", "jo", "tired", daysSince = 21)
                )
            ),
            onRetry = {},
            onFriendClick = {},
            onFriendHold = {},
            onYouClick = {},
            onIncomingClick = {}
        )
    }
}
