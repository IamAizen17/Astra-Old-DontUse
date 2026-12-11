package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.toxxictech.astra.ui.components.AstraButton
import com.toxxictech.astra.ui.components.AstraPage
import com.toxxictech.astra.ui.components.CompositionViewer
import com.toxxictech.astra.ui.components.EditorTransport
import com.toxxictech.astra.ui.components.LayerInspectorPanel
import com.toxxictech.astra.ui.components.LayerTypePicker
import com.toxxictech.astra.ui.components.TimelinePanel
import com.toxxictech.astra.ui.model.CompositionSettings
import com.toxxictech.astra.ui.model.EditorLayer
import com.toxxictech.astra.ui.model.LayerKind

@Composable
fun EditorScreen(
    composition: CompositionSettings,
    layers: List<EditorLayer>,
    selectedLayerId: String?,
    onBack: () -> Unit,
    onSelectLayer: (String?) -> Unit,
    onAddLayer: (LayerKind) -> Unit,
    onRenameLayer: (String, String) -> Unit,
    onToggleLayer: (String) -> Unit,
    onDeleteLayer: (String) -> Unit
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
                            LayerInspectorPanel(
                                layer = selectedLayer,
                                onRename = { onRenameLayer(selectedLayer.id, it) },
                                onToggleEnabled = { onToggleLayer(selectedLayer.id) },
                                onDelete = { onDeleteLayer(selectedLayer.id) }
                            )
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
                        LayerInspectorPanel(
                            layer = selectedLayer,
                            onRename = { onRenameLayer(selectedLayer.id, it) },
                                onToggleEnabled = { onToggleLayer(selectedLayer.id) },
                                onDelete = { onDeleteLayer(selectedLayer.id) }
                        )
                    }
                }
            }
        }
    }
}
