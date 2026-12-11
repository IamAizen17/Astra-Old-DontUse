package com.toxxictech.astra.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.theme.AstraColors
import com.toxxictech.astra.ui.theme.AstraCorners
import com.toxxictech.astra.ui.theme.AstraSpacing
import com.toxxictech.astra.ui.theme.AstraTypeScale

@Composable
fun AstraPage(
    title: String,
    subtitle: String? = null,
    actions: @Composable RowScope.() -> Unit = {},
    content: @Composable ColumnScope.() -> Unit
) {
    Column(
        Modifier.fillMaxSize()
            .background(AstraColors.Background)
            .statusBarsPadding()
            .padding(horizontal = AstraSpacing.xLarge)
    ) {
        Row(
            Modifier.fillMaxWidth().padding(top = 14.dp, bottom = 18.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                Text(title, color = AstraColors.Text, fontSize = AstraTypeScale.title, fontWeight = FontWeight.SemiBold, maxLines = 1)
                if (subtitle != null) {
                    Text(subtitle, color = AstraColors.Muted, fontSize = AstraTypeScale.micro, letterSpacing = 1.6.sp, fontWeight = FontWeight.Medium)
                }
            }
            actions()
        }
        content()
    }
}

@Composable
fun SectionHeading(title: String, trailing: String? = null) {
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Text(title, color = AstraColors.Text, fontSize = AstraTypeScale.section, fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
        if (trailing != null) Text(trailing, color = AstraColors.Muted, fontSize = AstraTypeScale.caption)
    }
}

@Composable
fun SurfaceCard(
    modifier: Modifier = Modifier,
    color: Color = AstraColors.Surface,
    content: @Composable ColumnScope.() -> Unit
) {
    val shape = RoundedCornerShape(AstraCorners.large)
    Column(
        modifier.clip(shape)
            .background(color)
            .border(1.dp, AstraColors.Border.copy(alpha = 0.72f), shape)
            .padding(AstraSpacing.large),
        content = content
    )
}

enum class AstraDestination(val label: String, val symbol: String) {
    HOME("Home", "⌂"),
    PROJECTS("Projects", "▤"),
    ASSETS("Assets", "▦"),
    SETTINGS("Settings", "⚙")
}

@Composable
fun AstraBottomBar(selected: AstraDestination, onSelect: (AstraDestination) -> Unit) {
    Row(
        Modifier.fillMaxWidth()
            .navigationBarsPadding()
            .padding(top = 10.dp, bottom = 5.dp)
            .clip(RoundedCornerShape(18.dp))
            .background(AstraColors.Surface)
            .border(1.dp, AstraColors.Border, RoundedCornerShape(18.dp))
            .padding(5.dp),
        horizontalArrangement = Arrangement.spacedBy(4.dp)
    ) {
        AstraDestination.entries.forEach { destination ->
            val active = selected == destination
            Column(
                Modifier.weight(1f)
                    .clip(RoundedCornerShape(13.dp))
                    .background(if (active) AstraColors.AccentDim else Color.Transparent)
                    .clickable { onSelect(destination) }
                    .padding(vertical = 8.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(2.dp)
            ) {
                Text(destination.symbol, color = if (active) AstraColors.AccentBright else AstraColors.Muted, fontSize = 18.sp, fontWeight = FontWeight.SemiBold)
                Text(destination.label, color = if (active) AstraColors.Text else AstraColors.Muted, fontSize = 10.sp, fontWeight = if (active) FontWeight.SemiBold else FontWeight.Normal)
            }
        }
    }
}

@Composable
fun StatusLabel(text: String, color: Color = AstraColors.Muted) {
    Row(
        Modifier.clip(RoundedCornerShape(50))
            .background(color.copy(alpha = 0.12f))
            .padding(horizontal = 9.dp, vertical = 5.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(6.dp)
    ) {
        Box(Modifier.size(5.dp).clip(RoundedCornerShape(50)).background(color))
        Text(text, color = color, fontSize = 10.sp, fontWeight = FontWeight.Medium)
    }
}
