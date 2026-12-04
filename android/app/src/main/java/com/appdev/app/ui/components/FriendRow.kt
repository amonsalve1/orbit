package com.appdev.app.ui.components

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Call
import androidx.compose.material.icons.outlined.ChatBubbleOutline
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.tooling.preview.Preview
import com.appdev.app.data.model.Friend
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Sizes
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.daysAgo
import com.appdev.app.util.firstName

@OptIn(ExperimentalFoundationApi::class)
@Composable
fun FriendRow(
    friend: Friend,
    onClick: () -> Unit,
    onMessage: () -> Unit,
    onCall: () -> Unit,
    modifier: Modifier = Modifier,
    onLongClick: () -> Unit = {}
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .combinedClickable(onClick = onClick, onLongClick = onLongClick)
            .padding(vertical = Padding.small),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Padding.medium)
    ) {
        Avatar(name = friend.name, url = friend.avatarUrl, size = Sizes.avatar)
        Column(modifier = Modifier.weight(1f)) {
            Text(text = firstName(friend.name), style = MaterialTheme.typography.titleMedium)
            Text(text = daysAgo(friend.signalDays), style = MaterialTheme.typography.bodyMedium, color = TextMuted)
        }
        IconCircleButton(icon = Icons.Outlined.ChatBubbleOutline, contentDescription = "message", onClick = onMessage)
        IconCircleButton(icon = Icons.Outlined.Call, contentDescription = "call", onClick = onCall)
    }
}

@Preview(showBackground = true, backgroundColor = 0xFF0B0B10)
@Composable
private fun FriendRowPreview() {
    OrbitTheme {
        FriendRow(
            friend = Friend(id = 2, name = "Sam Rivera", username = "sam", signalDays = 1),
            onClick = {},
            onMessage = {},
            onCall = {}
        )
    }
}
