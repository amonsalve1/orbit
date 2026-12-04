package com.appdev.app.ui.screens

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.ArrowUpward
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.FeedEntry
import com.appdev.app.ui.components.Avatar
import com.appdev.app.ui.components.EmptyStateView
import com.appdev.app.ui.components.ErrorStateView
import com.appdev.app.ui.components.IconCircleButton
import com.appdev.app.ui.components.LoadingView
import com.appdev.app.ui.components.MoonBall
import com.appdev.app.ui.components.OrbitTextField
import com.appdev.app.ui.components.SectionLabel
import com.appdev.app.ui.components.Toast
import com.appdev.app.ui.theme.OnLight
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Peach
import com.appdev.app.ui.theme.Sizes
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.util.layerColor
import com.appdev.app.util.layerFor
import com.appdev.app.util.timeAgo
import com.appdev.app.viewmodel.CatchUpViewModel

@Composable
fun CatchUpScreen(
    onClose: () -> Unit,
    catchUpViewModel: CatchUpViewModel = hiltViewModel()
) {
    val uiState by catchUpViewModel.uiState.collectAsStateWithLifecycle()
    val feed = uiState.feed

    BackHandler { catchUpViewModel.markSeen(onClose) }

    Box(
        modifier = Modifier
            .fillMaxSize()
            .safeDrawingPadding()
    ) {
        when {
            feed?.isEmpty() == true -> EmptyStateView(message = "you're all caught up")
            feed != null -> Transmissions(
                feed = feed,
                reply = uiState.reply,
                onReplyChange = catchUpViewModel::setReply,
                onSend = catchUpViewModel::sendReply
            )
            uiState.error != null -> ErrorStateView(message = uiState.error.orEmpty(), onRetry = catchUpViewModel::load)
            else -> LoadingView()
        }

        IconCircleButton(
            icon = Icons.Outlined.Close,
            contentDescription = "close",
            onClick = { catchUpViewModel.markSeen(onClose) },
            modifier = Modifier
                .align(Alignment.TopEnd)
                .padding(Padding.screen)
        )

        Toast(
            message = uiState.toast,
            onDone = catchUpViewModel::clearToast,
            modifier = Modifier
                .align(Alignment.TopCenter)
                .padding(top = 72.dp)
        )
    }
}

@Composable
private fun Transmissions(
    feed: List<FeedEntry>,
    reply: String,
    onReplyChange: (String) -> Unit,
    onSend: (FeedEntry) -> Unit
) {
    val pager = rememberPagerState { feed.size }

    Column(modifier = Modifier.fillMaxSize()) {
        Text(
            text = "TRANSMISSION ${pager.currentPage + 1} of ${feed.size}",
            style = MaterialTheme.typography.titleMedium,
            modifier = Modifier.padding(Padding.screen).padding(top = 10.dp)
        )

        HorizontalPager(state = pager, modifier = Modifier.weight(1f)) { page ->
            Transmission(entry = feed[page])
        }

        val current = feed[pager.currentPage]
        if (current.kind == "item") {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .imePadding()
                    .padding(Padding.screen),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Padding.medium)
            ) {
                OrbitTextField(
                    value = reply,
                    onValueChange = onReplyChange,
                    placeholder = "send to ${current.from?.name?.let(::firstName).orEmpty()}",
                    modifier = Modifier.weight(1f)
                )
                Box(
                    modifier = Modifier
                        .size(Sizes.pill)
                        .clip(CircleShape)
                        .background(TextMain)
                        .clickable { onSend(current) },
                    contentAlignment = Alignment.Center
                ) {
                    Icon(Icons.Outlined.ArrowUpward, contentDescription = "send", tint = OnLight)
                }
            }
        }
    }
}

@Composable
private fun Transmission(entry: FeedEntry) {
    val from = entry.from
    val catalog = entry.item?.item ?: entry.send?.item
    val layer = layerFor(catalog?.kind.orEmpty())
    val color = layerColor(layer)

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(horizontal = Padding.screen),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        if (from != null) {
            Row(
                modifier = Modifier.fillMaxWidth().padding(top = Padding.large),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(Padding.medium)
            ) {
                Avatar(user = from, size = Sizes.avatar)
                Column {
                    Text(text = firstName(from.name), style = MaterialTheme.typography.titleMedium)
                    Text(
                        text = "${headline(entry)}, ${timeAgo(entry.timestamp)}",
                        style = MaterialTheme.typography.bodyMedium,
                        color = TextMuted
                    )
                }
            }
        }

        Box(
            modifier = Modifier
                .weight(1f)
                .fillMaxWidth(),
            contentAlignment = Alignment.Center
        ) {
            Canvas(modifier = Modifier.size(300.dp)) {
                drawCircle(Brush.radialGradient(listOf(color.copy(alpha = 0.3f), Color.Transparent)))
                listOf(0.78f, 0.86f, 0.94f).forEach {
                    drawCircle(Color.White.copy(alpha = 0.35f), radius = size.minDimension / 2 * it, style = Stroke(1.dp.toPx()))
                }
                drawCircle(Peach, 4.dp.toPx(), center + Offset(-size.width * 0.38f, -size.height * 0.2f))
                drawCircle(Color(0xFFB9B2F5), 4.dp.toPx(), center + Offset(size.width * 0.3f, -size.height * 0.32f))
            }
            MoonBall(color = color, size = 180.dp)
        }

        catalog?.let {
            Text(
                text = listOfNotNull(it.title.uppercase(), it.subtitle?.uppercase()).joinToString(" by "),
                style = MaterialTheme.typography.titleMedium,
                textAlign = TextAlign.Center
            )
        }
        entry.reply?.let {
            Text(
                text = "\"${it.text}\"",
                style = MaterialTheme.typography.bodyLarge,
                color = TextMain,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(top = Padding.small)
            )
        }
        SectionLabel(
            if (entry.kind == "item") "now $layer" else layer,
            color = color,
            modifier = Modifier.padding(top = Padding.medium, bottom = Padding.section)
        )
    }
}

private fun headline(entry: FeedEntry): String {
    return when (entry.kind) {
        "send" -> "sent you a capsule"
        "reply" -> "replied to your moon"
        else -> "new to their atmosphere"
    }
}
