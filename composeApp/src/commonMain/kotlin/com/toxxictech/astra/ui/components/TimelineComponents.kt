package com.toxxictech.astra.ui.components

import androidx.compose.foundation.background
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
import com.toxxictech.astra.ui.model.EditorLayer
import com.toxxictech.astra.ui.model.LayerKind
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun TimelineRuler(durationSeconds: Int, modifier: Modifier = Modifier) {
    val end = durationSeconds.coerceAtLeast(1)
    val markers = listOf(0, end / 3, (end * 2) / 3, end).distinct()
    Row(
        modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        markers.forEach { second ->
            Text(formatTime(second), color = AstraColors.Muted, fontSize = 9.sp)
        }
    }
}

@Composable
fun TimelineLayerRow(
    layer: EditorLayer,
    selected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    val shape = RoundedCornerShape(9.dp)
    Row(
        modifier.fillMaxWidth()
            .clip(shape)
            .background(if (selected) AstraColors.AccentDim else AstraColors.Elevated)
            .clickable(onClick = onClick)
            .padding(horizontal = 10.dp, vertical = 11.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(
            Modifier.width(3.dp).height(20.dp)
                .clip(RoundedCornerShape(2.dp))
                .background(layerColor(layer.kind))
        )
        Spacer(Modifier.width(9.dp))
        Text(layer.kind.label.uppercase(), color = AstraColors.Muted, fontSize = 8.sp, letterSpacing = 0.5.sp)
        Spacer(Modifier.width(8.dp))
        Text(
            layer.name,
            color = AstraColors.Text,
            fontSize = 11.sp,
            fontWeight = if (selected) FontWeight.SemiBold else FontWeight.Normal,
            maxLines = 1,
            modifier = Modifier.weight(1f)
        )
        Text(if (layer.enabled) "●" else "○", color = if (layer.enabled) AstraColors.Green else AstraColors.Muted, fontSize = 8.sp)
    }
}

private fun formatTime(seconds: Int): String {
    val minutes = seconds / 60
    val remainder = seconds % 60
    val mm = if (minutes < 10) "0$minutes" else minutes.toString()
    val ss = if (remainder < 10) "0$remainder" else remainder.toString()
    return "$mm:$ss"
}

private fun layerColor(kind: LayerKind): Color = when (kind) {
    LayerKind.TEXT -> AstraColors.AccentBright
    LayerKind.SHAPE -> Color(0xFFE2B875)
    LayerKind.SOLID -> Color(0xFF9BA8BA)
}
