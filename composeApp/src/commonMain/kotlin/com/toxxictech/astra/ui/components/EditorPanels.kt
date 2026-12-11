package com.toxxictech.astra.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.model.CompositionSettings
import com.toxxictech.astra.ui.model.EditorLayer
import com.toxxictech.astra.ui.model.LayerKind
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun CompositionViewer(
    composition: CompositionSettings,
    modifier: Modifier = Modifier
) {
    Box(
        modifier.fillMaxWidth().background(ColorBlack, RoundedCornerShape(14.dp)),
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
            Text("Viewer is awaiting the native render engine", color = AstraColors.Muted, fontSize = 10.sp)
        }
    }
}

@Composable
fun EditorTransport(
    onToggleLayerPicker: () -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text("00:00:00:00", color = AstraColors.Text, fontSize = 14.sp)
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            AstraButton("Preview unavailable", {}, primary = false, enabled = false)
            AstraButton("+ Layer", onToggleLayerPicker)
        }
    }
}

@Composable
fun LayerTypePicker(
    onAddLayer: (LayerKind) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),
        horizontalArrangement = Arrangement.spacedBy(7.dp)
    ) {
        LayerKind.entries.forEach { kind ->
            AstraButton(kind.label, { onAddLayer(kind) }, primary = false)
        }
    }
}

@Composable
fun TimelinePanel(
    layers: List<EditorLayer>,
    selectedLayerId: String?,
    onSelectLayer: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Column(modifier) {
        SectionHeading("Timeline", "${layers.size} layers")
        Spacer(Modifier.height(8.dp))
        SurfaceCard(Modifier.fillMaxWidth().weight(1f)) {
            TimelineRuler()
            Spacer(Modifier.height(8.dp))
            if (layers.isEmpty()) {
                Box(Modifier.fillMaxWidth().weight(1f), contentAlignment = Alignment.Center) {
                    Text("Add a layer to begin", color = AstraColors.Muted, fontSize = 12.sp)
                }
            } else {
                Column(
                    Modifier.fillMaxWidth().weight(1f).verticalScroll(rememberScrollState()),
                    verticalArrangement = Arrangement.spacedBy(7.dp)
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

private val ColorBlack = androidx.compose.ui.graphics.Color(0xFF050607)
