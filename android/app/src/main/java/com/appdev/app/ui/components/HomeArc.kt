package com.appdev.app.ui.components

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathEffect
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.unit.dp
import com.appdev.app.ui.theme.Background
import com.appdev.app.ui.theme.Peach
import com.appdev.app.ui.theme.TextMain

@Composable
fun HomeArc(progress: Float, modifier: Modifier = Modifier) {
    Canvas(
        modifier = modifier
            .fillMaxWidth()
            .height(56.dp)
    ) {
        val r = 12.dp.toPx()
        val start = Offset(r, size.height - r)
        val end = Offset(size.width - r, size.height - r)
        val control = Offset(size.width / 2, -size.height * 0.4f)

        val path = Path().apply {
            moveTo(start.x, start.y)
            quadraticTo(control.x, control.y, end.x, end.y)
        }
        drawPath(
            path,
            color = Color.White.copy(alpha = 0.5f),
            style = Stroke(1.5.dp.toPx(), pathEffect = PathEffect.dashPathEffect(floatArrayOf(10f, 10f)))
        )

        listOf(start, end).forEach {
            drawCircle(Background, r, it)
            drawCircle(TextMain, r, it, style = Stroke(1.5.dp.toPx()))
        }

        val t = progress.coerceIn(0.05f, 0.95f)
        val u = 1 - t
        val dot = Offset(
            u * u * start.x + 2 * u * t * control.x + t * t * end.x,
            u * u * start.y + 2 * u * t * control.y + t * t * end.y
        )
        drawCircle(Peach, 8.dp.toPx(), dot)
    }
}
