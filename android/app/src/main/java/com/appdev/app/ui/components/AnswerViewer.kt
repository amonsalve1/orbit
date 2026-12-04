package com.appdev.app.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Close
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import coil3.compose.AsyncImage
import com.appdev.app.data.model.Prompt
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Sizes
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.util.mediaUrl
import com.appdev.app.util.timeAgo

@Composable
fun AnswerViewer(
    prompt: Prompt,
    start: Int,
    onDismiss: () -> Unit
) {
    val pager = rememberPagerState(initialPage = start) { prompt.answers.size }

    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false)
    ) {
        OrbitBackground {
            Column(modifier = Modifier.safeDrawingPadding()) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(Padding.screen)
                ) {
                    Text(
                        text = "${pager.currentPage + 1} of ${prompt.answers.size}",
                        style = MaterialTheme.typography.bodyMedium,
                        modifier = Modifier.align(Alignment.CenterStart)
                    )
                    IconCircleButton(
                        icon = Icons.Outlined.Close,
                        contentDescription = "close",
                        onClick = onDismiss,
                        modifier = Modifier.align(Alignment.CenterEnd)
                    )
                }

                Text(
                    text = prompt.text,
                    style = MaterialTheme.typography.titleLarge,
                    textAlign = TextAlign.Center,
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = Padding.screen)
                )

                HorizontalPager(state = pager, modifier = Modifier.fillMaxSize()) { page ->
                    val answer = prompt.answers[page]
                    Column(
                        modifier = Modifier.padding(Padding.section),
                        verticalArrangement = Arrangement.spacedBy(Padding.large),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        answer.photoUrl?.let {
                            AsyncImage(
                                model = mediaUrl(it),
                                contentDescription = null,
                                contentScale = ContentScale.Crop,
                                modifier = Modifier
                                    .fillMaxWidth(0.8f)
                                    .aspectRatio(0.8f)
                                    .clip(RoundedCornerShape(18.dp))
                            )
                        }
                        answer.audioUrl?.let { AudioRow(url = it) }
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(Padding.small)
                        ) {
                            Avatar(user = answer.user, size = Sizes.avatarSmall)
                            Column {
                                Text(text = firstName(answer.user.name), style = MaterialTheme.typography.bodyLarge)
                                Text(text = timeAgo(answer.timestamp), style = MaterialTheme.typography.labelSmall, color = TextMuted)
                            }
                        }
                    }
                }
            }
        }
    }
}
