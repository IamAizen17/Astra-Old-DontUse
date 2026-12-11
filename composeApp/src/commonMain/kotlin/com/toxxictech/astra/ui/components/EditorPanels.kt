package com.toxxictech.astra.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.model.CompositionSettings
import com.toxxictech.astra.ui.model.EditorLayer
import com.toxxictech.astra.ui.model.LayerKind
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun CompositionViewer(composition: CompositionSettings, modifier: Modifier = Modifier) {
    Column(
        modifier.fillMaxWidth()
            .clip(RoundedCornerShape(16.dp))
            .background(ColorBlack)
            .padding(13.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("COMPOSITION VIEWER", color = AstraColors.Muted, fontSize = 9.sp, letterSpacing = 1.2.sp)
            Spacer(Modifier.weight(1f))
            Text("${composition.width} × ${composition.height}", color = AstraColors.Muted, fontSize = 9.sp)
        }
        Spacer(Modifier.height(9.dp))
        Box(Modifier.fillMaxWidth().weight(1f), contentAlignment = Alignment.Center) {
            Box(
                Modifier.fillMaxWidth(0.78f)
                    .aspectRatio(composition.width.toFloat() / composition.height.toFloat())
                    .clip(RoundedCornerShape(3.dp))
                    .background(AstraColors.Elevated),
                contentAlignment = Alignment.Center
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text("A", color = AstraColors.AccentBright, fontSize = 38.sp)
                    Text("ASTRA", color = AstraColors.Muted, fontSize = 8.sp, letterSpacing = 2.sp)
                }
            }
        }
        Row(verticalAlignment = Alignment.CenterVertically) {
            StatusLabel("RENDER ENGINE NOT CONNECTED", AstraColors.Orange)
            Spacer(Modifier.weight(1f))
            Text("FIT", color = AstraColors.Subtle, fontSize = 9.sp)
        }
    }
}

@Composable
fun EditorTransport(onToggleLayerPicker: () -> Unit, modifier: Modifier = Modifier) {
    Row(
        modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text("00:00:00:00", color = AstraColors.Text, fontSize = 15.sp)
            Text("CURRENT TIME  ·  FRAME 0", color = AstraColors.Muted, fontSize = 8.sp, letterSpacing = 1.sp)
        }
        AstraButton("Preview off", {}, primary = false, enabled = false)
        AstraButton("＋ Layer", onToggleLayerPicker)
    }
}

@Composable
fun LayerTypePicker(onAddLayer: (LayerKind) -> Unit, modifier: Modifier = Modifier) {
    Column(modifier.fillMaxWidth(), verticalArrangement = Arrangement.spacedBy(7.dp)) {
        Text("ADD TO COMPOSITION", color = AstraColors.Muted, fontSize = 9.sp, letterSpacing = 1.2.sp)
        Row(
            Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(7.dp)
        ) {
            LayerKind.entries.forEach { kind ->
                AstraButton(kind.label, { onAddLayer(kind) }, primary = false)
            }
        }
        Text("Footage and audio become available after media import is implemented.", color = AstraColors.Subtle, fontSize = 9.sp)
    }
}

@Composable
fun TimelinePanel(
    compositionName: String,
    durationSeconds: Int,
    layers: List<EditorLayer>,
    selectedLayerId: String?,
    onSelectLayer: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Column(modifier) {
        SectionHeading("Timeline", "${layers.size + 1} TRACKS")
        Spacer(Modifier.height(8.dp))
        SurfaceCard(Modifier.fillMaxWidth().weight(1f)) {
            TimelineRuler(durationSeconds)
            Spacer(Modifier.height(10.dp))
            TimelineRootRow(compositionName)
            Spacer(Modifier.height(7.dp))
            if (layers.isEmpty()) {
                Box(Modifier.fillMaxWidth().weight(1f), contentAlignment = Alignment.Center) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text("No layers yet", color = AstraColors.Text, fontSize = 12.sp)
                        Text("Add text, shape or solid to begin.", color = AstraColors.Muted, fontSize = 10.sp)
                    }
                }
            } else {
                Column(
                    Modifier.fillMaxWidth().weight(1f).verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    layers.forEach { layer ->
                        TimelineLayerRow(
                            layer = layer,
                            selected = selectedLayerId == layer.id,
                            onClick = { onSelectLayer(layer.id) }
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun TimelineRootRow(name: String) {
    Row(
        Modifier.fillMaxWidth()
            .clip(RoundedCornerShape(8.dp))
            .background(AstraColors.AccentDim)
            .padding(horizontal = 9.dp, vertical = 9.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(Modifier.width(3.dp).height(20.dp).clip(RoundedCornerShape(2.dp)).background(AstraColors.AccentBright))
        Spacer(Modifier.width(8.dp))
        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(2.dp)) {
            Text("ROOT COMPOSITION", color = AstraColors.AccentBright, fontSize = 8.sp, letterSpacing = 0.8.sp)
            Text(name, color = AstraColors.Text, fontSize = 11.sp, maxLines = 1)
        }
        Text("00:00", color = AstraColors.Muted, fontSize = 9.sp)
    }
}

private val ColorBlack = androidx.compose.ui.graphics.Color(0xFF07060B)
