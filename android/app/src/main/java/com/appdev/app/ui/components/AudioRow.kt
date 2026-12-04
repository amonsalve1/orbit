package com.appdev.app.ui.components

import android.media.AudioAttributes
import android.media.MediaPlayer
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Pause
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.unit.dp
import com.appdev.app.ui.theme.CardBorder
import com.appdev.app.ui.theme.OnLight
import com.appdev.app.ui.theme.SurfaceGlass
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.mediaUrl
import kotlin.math.abs
import kotlin.math.sin

@Composable
fun AudioRow(
    url: String,
    modifier: Modifier = Modifier,
    label: String? = null
) {
    var playing by remember(url) { mutableStateOf(false) }
    val player = remember(url) {
        MediaPlayer().apply {
            setAudioAttributes(AudioAttributes.Builder().setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build())
            setOnCompletionListener { playing = false }
        }
    }
    var prepared by remember(url) { mutableStateOf(false) }

    DisposableEffect(url) {
        onDispose { player.release() }
    }

    fun toggle() {
        if (playing) {
            player.pause()
            playing = false
            return
        }
        if (prepared) {
            player.start()
            playing = true
            return
        }
        runCatching {
            player.setDataSource(mediaUrl(url))
            player.setOnPreparedListener {
                prepared = true
                it.start()
                playing = true
            }
            player.prepareAsync()
        }
    }

    val shape = RoundedCornerShape(18.dp)
    Row(
        modifier = modifier
            .fillMaxWidth()
            .clip(shape)
            .background(SurfaceGlass)
            .border(1.dp, CardBorder, shape)
            .clickable(onClick = ::toggle)
            .padding(horizontal = 12.dp, vertical = 10.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Box(
            modifier = Modifier
                .size(36.dp)
                .clip(CircleShape)
                .background(TextMain),
            contentAlignment = Alignment.Center
        ) {
            Icon(
                imageVector = if (playing) Icons.Filled.Pause else Icons.Filled.PlayArrow,
                contentDescription = if (playing) "pause" else "play",
                tint = OnLight
            )
        }
        Row(
            modifier = Modifier.weight(1f),
            horizontalArrangement = Arrangement.spacedBy(3.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            repeat(22) { i ->
                Box(
                    modifier = Modifier
                        .width(3.dp)
                        .height((6 + abs(sin(i * 1.3f + url.length)) * 20).dp)
                        .clip(CircleShape)
                        .background(if (playing) TextMain else TextMuted)
                )
            }
        }
        label?.let { Text(text = it, style = MaterialTheme.typography.bodyMedium, color = TextMuted) }
    }
}
