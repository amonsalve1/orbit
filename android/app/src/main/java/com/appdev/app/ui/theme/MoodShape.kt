package com.appdev.app.ui.theme

import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Outline
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.unit.Density
import androidx.compose.ui.unit.LayoutDirection
import com.appdev.app.data.model.MoodFamily

class MoodShape(private val points: FloatArray) : Shape {
    override fun createOutline(size: Size, layoutDirection: LayoutDirection, density: Density): Outline {
        val path = Path()
        var i = 0
        while (i < points.size) {
            val x = points[i] * size.width
            val y = points[i + 1] * size.height
            if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
            i += 2
        }
        path.close()
        return Outline.Generic(path)
    }
}

val MoodFamily.shape: MoodShape
    get() = shapes.getOrPut(this) { MoodShape(outline) }

private val shapes = mutableMapOf<MoodFamily, MoodShape>()
