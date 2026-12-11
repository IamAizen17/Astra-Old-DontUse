package com.toxxictech.astra.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

internal object AstraColors {
    val Background = Color(0xFF090B0E)
    val Surface = Color(0xFF11151A)
    val Elevated = Color(0xFF191F26)
    val Border = Color(0xFF29323B)
    val Text = Color(0xFFF2F5F7)
    val Muted = Color(0xFF929DA8)
    val Accent = Color(0xFF53D5C5)
    val AccentDim = Color(0xFF173D3A)
    val Blue = Color(0xFF6EA8FE)
    val Orange = Color(0xFFF0AE62)
    val Red = Color(0xFFE47777)
}

private val AstraDarkScheme = darkColorScheme(
    primary = AstraColors.Accent,
    onPrimary = Color(0xFF06201D),
    secondary = AstraColors.Blue,
    background = AstraColors.Background,
    surface = AstraColors.Surface,
    onBackground = AstraColors.Text,
    onSurface = AstraColors.Text,
    outline = AstraColors.Border
)

@Composable
fun AstraTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = AstraDarkScheme, content = content)
}
