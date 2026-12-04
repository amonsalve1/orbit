package com.appdev.app.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.dropShadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.shadow.Shadow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.appdev.app.data.model.Mood
import com.appdev.app.data.model.MoodFamily
import com.appdev.app.ui.theme.Background
import com.appdev.app.ui.theme.Mint
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.shape

@Composable
fun Planet(
    mood: Mood,
    size: Dp,
    modifier: Modifier = Modifier,
    initials: String? = null,
    showFace: Boolean = false,
    rim: Color = mood.color,
    online: Boolean = false
) {
    val shape = mood.family.shape
    val rimWidth = if (size > 100.dp) 3.dp else 1.5.dp

    Box(modifier = modifier.size(size)) {
        Box(
            modifier = Modifier
                .fillMaxSize()
                .dropShadow(shape, Shadow(radius = size / 4, color = mood.color.copy(alpha = 0.45f)))
                .clip(shape)
                .background(
                    Brush.radialGradient(
                        colors = listOf(mood.color.copy(alpha = 0.45f), Background.copy(alpha = 0.9f)),
                        center = Offset.Unspecified
                    )
                )
                .border(rimWidth, rim, shape),
            contentAlignment = Alignment.Center
        ) {
            if (showFace) {
                Canvas(modifier = Modifier.fillMaxSize()) { drawFace(mood.family) }
            } else if (initials != null) {
                Text(
                    text = initials,
                    style = MaterialTheme.typography.bodyLarge,
                    fontSize = (size.value * 0.34f).sp,
                    color = TextMain
                )
            }
        }

        if (online) {
            Box(
                modifier = Modifier
                    .align(Alignment.TopEnd)
                    .size(size * 0.28f)
                    .clip(CircleShape)
                    .background(Mint)
                    .border(2.dp, Background, CircleShape)
            )
        }
    }
}

// faces are drawn in a 100x100 box
private fun DrawScope.drawFace(family: MoodFamily) {
    val k = size.width / 100f
    val stroke = Stroke(width = 4f * k, cap = StrokeCap.Round)

    fun p(x: Float, y: Float) = Offset(x * k, y * k)

    when (family) {
        MoodFamily.BRIGHT -> {
            listOf(32f to 46f, 54f to 68f).forEach { (from, to) ->
                val path = Path().apply {
                    moveTo(from * k, 53f * k)
                    quadraticTo((from + 7f) * k, 43f * k, to * k, 53f * k)
                }
                drawPath(path, Color.White, style = stroke)
            }
        }

        MoodFamily.BUZZING -> {
            drawCircle(Color.White, 5.4f * k, p(38f, 49f))
            drawCircle(Color.White, 5.4f * k, p(62f, 49f))
        }

        MoodFamily.STEADY -> {
            drawCircle(Color.White, 3.6f * k, p(39f, 50f))
            drawCircle(Color.White, 3.6f * k, p(61f, 50f))
        }

        MoodFamily.STRETCHED -> {
            drawLine(Color.White, p(31f, 50f), p(44f, 50f), 4f * k, StrokeCap.Round)
            drawLine(Color.White, p(56f, 50f), p(69f, 50f), 4f * k, StrokeCap.Round)
        }

        MoodFamily.HEAVY -> {
            val left = Path().apply {
                moveTo(33f * k, 50f * k)
                quadraticTo(40f * k, 58f * k, 46f * k, 52f * k)
            }
            val right = Path().apply {
                moveTo(54f * k, 52f * k)
                quadraticTo(60f * k, 58f * k, 67f * k, 50f * k)
            }
            drawPath(left, Color.White, style = stroke)
            drawPath(right, Color.White, style = stroke)
        }
    }
}

@Composable
fun MoonBall(
    color: Color,
    size: Dp,
    modifier: Modifier = Modifier
) {
    Box(
        modifier = modifier
            .size(size)
            .dropShadow(CircleShape, Shadow(radius = size / 5, color = color.copy(alpha = 0.35f)))
            .clip(CircleShape)
            .drawBehind {
                drawRect(
                    Brush.radialGradient(
                        colors = listOf(Color.White.copy(alpha = 0.9f), color, color.copy(alpha = 0.6f)),
                        center = Offset(this.size.width * 0.35f, this.size.height * 0.3f),
                        radius = this.size.width * 0.9f
                    )
                )
            }
    )
}

@Preview(showBackground = true, backgroundColor = 0xFF0B0B10)
@Composable
private fun PlanetPreview() {
    OrbitTheme {
        Row {
            Planet(mood = Mood.SWAMPED, size = 120.dp, showFace = true)
            Planet(mood = Mood.HAPPY, size = 46.dp, initials = "KP", online = true)
        }
    }
}
