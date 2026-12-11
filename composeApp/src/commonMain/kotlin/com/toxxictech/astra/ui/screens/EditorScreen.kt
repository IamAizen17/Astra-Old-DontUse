package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.components.AstraButton
import com.toxxictech.astra.ui.components.AstraPage
import com.toxxictech.astra.ui.components.SectionHeading
import com.toxxictech.astra.ui.components.SurfaceCard
import com.toxxictech.astra.ui.model.CompositionSettings
import com.toxxictech.astra.ui.model.EditorLayer
import com.toxxictech.astra.ui.model.LayerKind
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun EditorScreen(
    composition: CompositionSettings,
    layers: List<EditorLayer>,
    selectedLayerId: String?,
    onBack: () -> Unit,
    onSelectLayer: (String?) -> Unit,
    onAddLayer: (LayerKind) -> Unit,
    onRenameLayer: (String, String) -> Unit
) {
    var playing by remember { mutableStateOf(false) }
    var showAddMenu by remember { mutableStateOf(false) }
    AstraPage(
        title = composition.name,
        subtitle = "${composition.width} × ${composition.height}  ·  ${composition.frameRate} FPS",
        actions = {
            AstraButton("Exit", onBack, primary = false)
        }
    ) {
        Column(Modifier.fillMaxWidth().weight(1f)) {
            Box(
                Modifier.fillMaxWidth().weight(0.9f)
                    .background(ColorBlack, RoundedCornerShape(14.dp)),
                contentAlignment = Alignment.Center
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Box(
                        Modifier.fillMaxWidth(0.76f).aspectRatio(
                            composition.width.toFloat() / composition.height.toFloat()
                        ).background(AstraColors.Elevated, RoundedCornerShape(4.dp)),
                        contentAlignment = Alignment.Center
                    ) {
                        Text("ASTRA", color = AstraColors.Muted, fontSize = 12.sp)
                    }
                    Spacer(Modifier.height(9.dp))
                    Text("Composition viewer · Preview engine pending", color = AstraColors.Muted, fontSize = 10.sp)
                }
            }
            Spacer(Modifier.height(12.dp))
            Row(
                Modifier.fillMaxWidth(),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Text("00:00:00:00", color = AstraColors.Text, fontSize = 14.sp)
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    AstraButton(if (playing) "Pause" else "Play", { playing = !playing }, primary = false)
                    AstraButton("+ Layer", { showAddMenu = !showAddMenu })
                }
            }
            if (showAddMenu) {
                Row(
                    Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(7.dp)
                ) {
                    LayerKind.entries.forEach { kind ->
                        AstraButton(kind.label, {
                            onAddLayer(kind)
                            showAddMenu = false
                        }, primary = false)
                    }
                }
            }
            Spacer(Modifier.height(12.dp))
            SectionHeading("Timeline", "${layers.size} layers")
            Spacer(Modifier.height(8.dp))
            SurfaceCard(Modifier.fillMaxWidth().weight(1f)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                    Text("00:00", color = AstraColors.Muted, fontSize = 10.sp)
                    Text("00:10", color = AstraColors.Muted, fontSize = 10.sp)
                    Text("00:20", color = AstraColors.Muted, fontSize = 10.sp)
                    Text("00:30", color = AstraColors.Muted, fontSize = 10.sp)
                }
                Spacer(Modifier.height(8.dp))
                if (layers.isEmpty()) {
                    Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                        Text("Add a layer to begin editing", color = AstraColors.Muted, fontSize = 12.sp)
                    }
                } else {
                    Column(verticalArrangement = Arrangement.spacedBy(7.dp)) {
                        layers.forEach { layer ->
                            Row(
                                Modifier.fillMaxWidth()
                                    .background(
                                        if (selectedLayerId == layer.id) AstraColors.AccentDim else AstraColors.Elevated,
                                        RoundedCornerShape(8.dp)
                                    ).clickable { onSelectLayer(layer.id) }
                                    .padding(horizontal = 10.dp, vertical = 12.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(layer.kind.label.take(1), color = AstraColors.Accent, fontSize = 11.sp)
                                Spacer(Modifier.width(9.dp))
                                Text(layer.name, color = AstraColors.Text, fontSize = 12.sp, modifier = Modifier.weight(1f))
                                Text(if (layer.enabled) "●" else "○", color = AstraColors.Muted, fontSize = 10.sp)
                            }
                        }
                    }
                }
            }
            Spacer(Modifier.height(8.dp))
            Row(
                Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(18.dp)
            ) {
                listOf("Layers", "Transform", "Effects", "Animate", "Audio").forEachIndexed { index, label ->
                    Text(
                        label,
                        color = if (index == 0) AstraColors.Accent else AstraColors.Muted,
                        fontSize = 12.sp,
                        modifier = Modifier.clickable { if (index != 0) onSelectLayer(selectedLayerId) }
                            .padding(vertical = 10.dp)
                    )
                }
            }
        }
    }
}

private val ColorBlack = androidx.compose.ui.graphics.Color(0xFF050607)
