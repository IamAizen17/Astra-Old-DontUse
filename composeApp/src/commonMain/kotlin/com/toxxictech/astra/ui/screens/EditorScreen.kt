package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.components.AstraButton
import com.toxxictech.astra.ui.components.AstraPage
import com.toxxictech.astra.ui.components.CompositionViewer
import com.toxxictech.astra.ui.components.EditorTransport
import com.toxxictech.astra.ui.components.LayerTypePicker
import com.toxxictech.astra.ui.components.StatusLabel
import com.toxxictech.astra.ui.components.TimelinePanel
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
    onAddLayer: (LayerKind) -> Unit
) {
    var showAddMenu by remember { mutableStateOf(false) }
    val selectedLayer = layers.firstOrNull { it.id == selectedLayerId }

    AstraPage(
        title = composition.name,
        subtitle = "${composition.width} × ${composition.height}  ·  ${composition.frameRate} FPS",
        actions = { AstraButton("Close", onBack, primary = false) }
    ) {
        BoxWithConstraints(Modifier.weight(1f)) {
            if (maxWidth >= 720.dp) {
                Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(14.dp)) {
                    Column(Modifier.weight(1.12f).fillMaxHeight()) {
                        CompositionViewer(composition, Modifier.weight(1f))
                        Spacer(Modifier.height(10.dp))
                        EditorTransport(onToggleLayerPicker = { showAddMenu = !showAddMenu })
                        if (showAddMenu) {
                            Spacer(Modifier.height(9.dp))
                            LayerTypePicker(onAddLayer = {
                                onAddLayer(it)
                                showAddMenu = false
                            })
                        }
                    }
                    Column(Modifier.weight(1f).fillMaxHeight()) {
                        TimelinePanel(
                            compositionName = composition.name,
                            durationSeconds = composition.durationSeconds,
                            layers = layers,
                            selectedLayerId = selectedLayerId,
                            onSelectLayer = onSelectLayer,
                            modifier = Modifier.weight(1f)
                        )
                        if (selectedLayer != null) {
                            Spacer(Modifier.height(10.dp))
                            SelectedLayerStatus(selectedLayer.name)
                        }
                    }
                }
            } else {
                Column(Modifier.fillMaxSize()) {
                    CompositionViewer(composition, Modifier.weight(0.92f))
                    Spacer(Modifier.height(9.dp))
                    EditorTransport(onToggleLayerPicker = { showAddMenu = !showAddMenu })
                    if (showAddMenu) {
                        Spacer(Modifier.height(8.dp))
                        LayerTypePicker(onAddLayer = {
                            onAddLayer(it)
                            showAddMenu = false
                        })
                    }
                    Spacer(Modifier.height(11.dp))
                    TimelinePanel(
                        compositionName = composition.name,
                        durationSeconds = composition.durationSeconds,
                        layers = layers,
                        selectedLayerId = selectedLayerId,
                        onSelectLayer = onSelectLayer,
                        modifier = Modifier.weight(1f)
                    )
                    if (selectedLayer != null) {
                        Spacer(Modifier.height(8.dp))
                        SelectedLayerStatus(selectedLayer.name)
                    }
                }
            }
        }
    }
}

@Composable
private fun SelectedLayerStatus(name: String) {
    Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
        Text("SELECTED", color = AstraColors.AccentBright, fontSize = 9.sp, fontWeight = FontWeight.SemiBold)
        Spacer(Modifier.width(8.dp))
        Text(name, color = AstraColors.Text, fontSize = 11.sp, maxLines = 1)
        Spacer(Modifier.weight(1f))
        StatusLabel("INSPECTOR PENDING")
    }
}
