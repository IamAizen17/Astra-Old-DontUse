package com.toxxictech.astra.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

internal object AstraColors {
    val Background = Color(0xFF0B0A12)
    val Surface = Color(0xFF14121D)
    val Elevated = Color(0xFF1D1A29)
    val Raised = Color(0xFF282338)
    val Border = Color(0xFF342D43)
    val Text = Color(0xFFF5F3FF)
    val Muted = Color(0xFFA39BAF)
    val Subtle = Color(0xFF756D82)
    val Accent = Color(0xFFA855F7)
    val AccentBright = Color(0xFFD8B4FE)
    val AccentStrong = Color(0xFF6D28D9)
    val AccentDim = Color(0xFF2B1B3D)
    val Blue = Color(0xFF8AB4FF)
    val Orange = Color(0xFFF0B66E)
    val Red = Color(0xFFFF777F)
    val Green = Color(0xFF65D6A5)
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
    val panel = 20.dp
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
    onPrimary = Color.White,
    secondary = AstraColors.AccentBright,
    onSecondary = Color(0xFF1A1026),
    tertiary = AstraColors.Blue,
    background = AstraColors.Background,
    surface = AstraColors.Surface,
    surfaceVariant = AstraColors.Elevated,
    onBackground = AstraColors.Text,
    onSurface = AstraColors.Text,
    outline = AstraColors.Border,
    error = AstraColors.Red
)

@Composable
fun AstraTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = AstraDarkScheme, content = content)
}
