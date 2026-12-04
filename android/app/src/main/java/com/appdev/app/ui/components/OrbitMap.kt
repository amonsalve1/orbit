package com.appdev.app.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.layout.size
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.appdev.app.data.model.Mood
import com.appdev.app.data.model.OrbitFriend
import com.appdev.app.data.model.Ring
import com.appdev.app.data.model.initials
import com.appdev.app.ui.theme.Background
import com.appdev.app.ui.theme.Line
import com.appdev.app.ui.theme.Mint
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Sizes
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.rememberReduceMotion
import com.appdev.app.viewmodel.SystemUiState
import kotlinx.coroutines.delay
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.min
import kotlin.math.sin

private val RingRadii = mapOf(Ring.INNER to 82f, Ring.MIDDLE to 126f, Ring.OUTER to 168f)

// keep the top right slice free for the ring labels
private const val LABEL_ANGLE = -PI / 4
private const val LABEL_GAP = PI / 4

@OptIn(ExperimentalFoundationApi::class)
@Composable
fun OrbitMap(
    uiState: SystemUiState,
    onFriendClick: (OrbitFriend) -> Unit,
    onFriendHold: (OrbitFriend) -> Unit,
    onYouClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val reduceMotion = rememberReduceMotion()

    BoxWithConstraints(
        modifier = modifier.fillMaxSize(),
        contentAlignment = Alignment.Center
    ) {
        val scale = min(maxWidth.value, maxHeight.value) / 393f

        Canvas(modifier = Modifier.fillMaxSize()) {
            val dash = PathEffect.dashPathEffect(floatArrayOf(10.dp.toPx(), 5.dp.toPx(), 2.dp.toPx(), 5.dp.toPx()))
            Ring.entries.forEach { ring ->
                val r = RingRadii.getValue(ring) * scale * density
                drawCircle(
                    color = Color.White.copy(alpha = 0.45f),
                    radius = r,
                    style = Stroke(width = 1.dp.toPx(), pathEffect = dash)
                )
                listOf(0.9, 2.6, 4.3).forEach { a ->
                    val angle = a + ring.ordinal * 0.7
                    drawCircle(
                        color = Color.White,
                        radius = 2.5.dp.toPx(),
                        center = center + Offset((r * cos(angle)).toFloat(), (r * sin(angle)).toFloat())
                    )
                }
            }
        }

        Ring.entries.forEach { ring ->
            val r = RingRadii.getValue(ring) * scale + 14f
            Text(
                text = ring.label,
                style = MaterialTheme.typography.bodyMedium,
                color = TextMain.copy(alpha = 0.8f),
                modifier = Modifier.offset(
                    x = (r * cos(LABEL_ANGLE)).toFloat().dp,
                    y = (r * sin(LABEL_ANGLE)).toFloat().dp
                )
            )
        }

        Planet(
            mood = Mood.from(uiState.me?.mood),
            size = Sizes.youPlanet,
            initials = "you",
            rim = TextMain,
            modifier = Modifier.combinedClickable(onClick = onYouClick)
        )

        var order = 0
        Ring.entries.forEach { ring ->
            val friends = uiState.friendsIn(ring)
            val r = RingRadii.getValue(ring) * scale
            friends.forEachIndexed { index, friend ->
                val delayMs = 60 * order++
                val angle = slotAngle(index, friends.size, ring)
                PlanetSlot(
                    friend = friend,
                    online = friend.friendId in uiState.online,
                    pulsing = friend.friendId == uiState.pulsing,
                    pulsedBack = friend.friendId == uiState.pulsedBack,
                    delayMs = delayMs,
                    reduceMotion = reduceMotion,
                    x = (r * cos(angle)).toFloat().dp,
                    y = (r * sin(angle)).toFloat().dp,
                    onClick = { onFriendClick(friend) },
                    onHold = { onFriendHold(friend) }
                )
            }
        }
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun PlanetSlot(
    friend: OrbitFriend,
    online: Boolean,
    pulsing: Boolean,
    pulsedBack: Boolean,
    delayMs: Int,
    reduceMotion: Boolean,
    x: Dp,
    y: Dp,
    onClick: () -> Unit,
    onHold: () -> Unit
) {
    val outer = friend.daysSince >= 10
    val haptics = LocalHapticFeedback.current

    val pop = remember { Animatable(if (reduceMotion) 1f else 0.4f) }
    val appeared = remember { Animatable(if (reduceMotion) 1f else 0f) }
    LaunchedEffect(Unit) {
        if (reduceMotion) return@LaunchedEffect
        delay(delayMs.toLong())
        appeared.snapTo(1f)
        pop.animateTo(1f, spring(dampingRatio = 0.5f, stiffness = 300f))
    }

    val wobble = if (outer && !reduceMotion) {
        val transition = rememberInfiniteTransition(label = "wobble")
        transition.animateFloat(
            initialValue = -0.04f,
            targetValue = 0.04f,
            animationSpec = infiniteRepeatable(tween(2200), RepeatMode.Reverse),
            label = "squash"
        ).value
    } else {
        0f
    }

    Box(
        modifier = Modifier.offset(x = x, y = y),
        contentAlignment = Alignment.Center
    ) {
        if (pulsing) PulseRing(color = Mood.from(friend.mood).color)

        Box(
            modifier = Modifier
                .size(Sizes.planet)
                .graphicsLayer {
                    scaleX = pop.value * (1f + wobble)
                    scaleY = pop.value * (1f - wobble)
                    alpha = appeared.value * (if (outer) 0.6f else 1f)
                }
                .combinedClickable(
                    onClick = onClick,
                    onLongClick = {
                        haptics.performHapticFeedback(HapticFeedbackType.LongPress)
                        onHold()
                    }
                )
        ) {
            Planet(
                mood = Mood.from(friend.mood),
                size = Sizes.planet,
                initials = friend.initials,
                online = online
            )
        }

        if (pulsedBack) {
            PulsedBackTag(
                name = friend.name.substringBefore(" "),
                modifier = Modifier.offset(y = Sizes.planet / 2 + 14.dp)
            )
        }
    }
}

@Composable
private fun PulseRing(color: Color) {
    val progress = remember { Animatable(0f) }
    LaunchedEffect(Unit) {
        progress.animateTo(1f, tween(1100))
    }
    Canvas(modifier = Modifier.size(Sizes.planet * 3)) {
        val p = progress.value
        drawCircle(
            color = color.copy(alpha = (1f - p) * 0.8f),
            radius = Sizes.planet.toPx() / 2 * (1f + p * 2f),
            style = Stroke(width = 2.dp.toPx())
        )
    }
}

@Composable
private fun PulsedBackTag(name: String, modifier: Modifier = Modifier) {
    Row(
        modifier = modifier
            .clip(CircleShape)
            .background(Background)
            .border(1.dp, Line, CircleShape)
            .padding(horizontal = 12.dp, vertical = 6.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Box(
            modifier = Modifier
                .size(8.dp)
                .clip(CircleShape)
                .background(Mint)
        )
        Text(
            text = "$name, pulsed back",
            style = MaterialTheme.typography.labelSmall,
            color = TextMain,
            maxLines = 1
        )
    }
}

private fun slotAngle(index: Int, count: Int, ring: Ring): Double {
    val start = LABEL_ANGLE + LABEL_GAP / 2
    val span = 2 * PI - LABEL_GAP
    val step = span / count
    val offset = ring.ordinal * 0.35
    return start + step * (index + 0.5) + offset * (if (count > 1) 1 else 0)
}

@Preview(showBackground = true, backgroundColor = 0xFF0B0B10, heightDp = 460)
@Composable
private fun OrbitMapPreview() {
    OrbitTheme {
        OrbitMap(
            uiState = SystemUiState(
                friends = listOf(
                    OrbitFriend(1, 2, "Maya Ong", "maya", "happy", daysSince = 1),
                    OrbitFriend(2, 3, "Sam Rivera", "sam", "excited", daysSince = 2),
                    OrbitFriend(3, 4, "Kai Park", "kai", "swamped", daysSince = 6),
                    OrbitFriend(4, 5, "Dani Bell", "dani", "proud", daysSince = 8),
                    OrbitFriend(5, 6, "Jo Lee", "jo", "tired", daysSince = 21)
                ),
                online = setOf(2, 3)
            ),
            onFriendClick = {},
            onFriendHold = {},
            onYouClick = {}
        )
    }
}
