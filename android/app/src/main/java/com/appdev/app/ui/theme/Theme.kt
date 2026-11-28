package com.appdev.app.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable

private val OrbitColorScheme = darkColorScheme(
    primary = TextMain,
    onPrimary = OnLight,
    secondary = Mint,
    onSecondary = OnLight,
    tertiary = Peach,
    background = Background,
    onBackground = TextMain,
    surface = Background,
    onSurface = TextMain,
    surfaceVariant = SurfaceGlass,
    onSurfaceVariant = TextMuted,
    surfaceContainerLow = Sheet,
    surfaceContainer = Sheet,
    surfaceContainerHigh = Sheet,
    outline = Line,
    outlineVariant = CardBorder,
    error = ErrorRed
)

@Composable
fun OrbitTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = OrbitColorScheme,
        typography = Typography,
        content = content
    )
}
