package com.appdev.app.ui.components

import androidx.compose.animation.core.LinearEasing
import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.spring
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.unit.dp
import coil3.compose.AsyncImage
import com.appdev.app.data.model.Mood
import com.appdev.app.ui.theme.GlowMoons
import com.appdev.app.ui.theme.Sizes
import com.appdev.app.ui.theme.SurfaceGlass
import com.appdev.app.ui.theme.shape
import com.appdev.app.util.rememberReduceMotion
import kotlin.math.cos
import kotlin.math.sin

@Composable
fun BigPlanet(
    mood: Mood,
    photoUrl: String?,
    flipped: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val reduceMotion = rememberReduceMotion()
    val angle by animateFloatAsState(
        targetValue = if (flipped) 180f else 0f,
        animationSpec = spring(dampingRatio = 0.6f, stiffness = 120f),
        label = "flip"
    )
    val orbit = rememberInfiniteTransition(label = "moons")
    val spin by orbit.animateFloat(
        initialValue = 0f,
        targetValue = (2 * Math.PI).toFloat(),
        animationSpec = infiniteRepeatable(tween(40_000, easing = LinearEasing), RepeatMode.Restart),
        label = "spin"
    )
    val turn = if (reduceMotion) 0f else spin
    val ring = Sizes.largePlanet + 64.dp

    Box(
        modifier = modifier.size(ring + 24.dp),
        contentAlignment = Alignment.Center
    ) {
        Canvas(modifier = Modifier.size(ring)) {
            drawCircle(
                color = Color.White.copy(alpha = 0.3f),
                style = Stroke(1.dp.toPx(), pathEffect = PathEffect.dashPathEffect(floatArrayOf(6f, 8f)))
            )
        }

        Box(
            modifier = Modifier
                .size(Sizes.largePlanet)
                .graphicsLayer {
                    rotationY = angle
                    cameraDistance = 12 * density
                }
                .clickable(
                    interactionSource = remember { MutableInteractionSource() },
                    indication = null,
                    onClick = onClick
                )
        ) {
            if (angle <= 90f || photoUrl == null) {
                Planet(mood = mood, size = Sizes.largePlanet, showFace = true)
            } else {
                val shape = mood.family.shape
                AsyncImage(
                    model = photoUrl,
                    contentDescription = null,
                    contentScale = ContentScale.Crop,
                    modifier = Modifier
                        .fillMaxSize()
                        .graphicsLayer { rotationY = 180f }
                        .clip(shape)
                        .background(SurfaceGlass)
                        .border(3.dp, mood.color, shape)
                )
            }
        }

        GlowMoons.forEachIndexed { i, color ->
            val a = turn + i * (Math.PI / 2).toFloat() + 0.6f
            val r = ring.value / 2
            MoonBall(
                color = color,
                size = if (i % 2 == 0) 20.dp else 16.dp,
                modifier = Modifier.offset(x = (r * cos(a)).dp, y = (r * sin(a)).dp)
            )
        }
    }
}
