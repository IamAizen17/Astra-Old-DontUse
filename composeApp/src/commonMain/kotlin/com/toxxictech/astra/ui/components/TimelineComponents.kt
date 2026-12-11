package com.toxxictech.astra.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.model.EditorLayer
import com.toxxictech.astra.ui.model.LayerKind
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun TimelineRuler(modifier: Modifier = Modifier) {
    Row(
        modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        listOf("00:00", "00:10", "00:20", "00:30").forEach { time ->
            Text(time, color = AstraColors.Muted, fontSize = 10.sp)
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
    Row(
        modifier.fillMaxWidth()
            .background(
                if (selected) AstraColors.AccentDim else AstraColors.Elevated,
                RoundedCornerShape(8.dp)
            )
            .clickable(onClick = onClick)
            .padding(horizontal = 10.dp, vertical = 11.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(
            Modifier.width(3.dp).height(18.dp)
                .background(layerColor(layer.kind), RoundedCornerShape(2.dp))
        )
        Spacer(Modifier.width(9.dp))
        Text(layer.kind.label, color = AstraColors.Muted, fontSize = 10.sp)
        Spacer(Modifier.width(8.dp))
        Text(
            layer.name,
            color = AstraColors.Text,
            fontSize = 12.sp,
            maxLines = 1,
            modifier = Modifier.weight(1f)
        )
    }
}

private fun layerColor(kind: LayerKind): Color = when (kind) {
    LayerKind.FOOTAGE -> AstraColors.Blue
    LayerKind.TEXT -> AstraColors.Accent
    LayerKind.SHAPE -> Color(0xFFC9A66B)
    LayerKind.SOLID -> Color(0xFFB7C0CA)
    LayerKind.AUDIO -> Color(0xFF70C88B)
    LayerKind.ADJUSTMENT -> Color(0xFFE18A8A)
}
