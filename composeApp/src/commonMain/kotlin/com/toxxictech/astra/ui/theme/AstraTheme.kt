package com.toxxictech.astra.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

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

internal object AstraSpacing {
    val xSmall = 4.dp
    val small = 8.dp
    val medium = 12.dp
    val large = 16.dp
    val xLarge = 20.dp
    val xxLarge = 28.dp
    val xxxLarge = 32.dp
}

internal object AstraCorners {
    val small = 8.dp
    val medium = 12.dp
    val large = 16.dp
    val panel = 18.dp
}

internal object AstraTypeScale {
    val micro = 10.sp
    val caption = 12.sp
    val body = 14.sp
    val section = 15.sp
    val title = 25.sp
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
