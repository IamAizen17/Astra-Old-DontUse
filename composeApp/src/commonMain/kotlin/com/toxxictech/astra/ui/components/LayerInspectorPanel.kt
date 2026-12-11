package com.toxxictech.astra.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.model.EditorLayer
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun LayerInspectorPanel(
    layer: EditorLayer,
    onRename: (String) -> Unit,
    onToggleEnabled: () -> Unit,
    onDelete: () -> Unit,
    modifier: Modifier = Modifier
) {
    var draftName by remember(layer.id, layer.name) { mutableStateOf(layer.name) }
    var confirmDelete by remember(layer.id) { mutableStateOf(false) }
    val normalizedName = draftName.trim()

    SurfaceCard(modifier.fillMaxWidth()) {
        Row(verticalAlignment = androidx.compose.ui.Alignment.CenterVertically) {
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                SectionHeading("Layer properties", layer.kind.label.uppercase())
                Text("Basic layer metadata", color = AstraColors.Muted, fontSize = 10.sp)
            }
            AstraButton(
                text = "Apply",
                onClick = { onRename(normalizedName) },
                primary = false,
                enabled = normalizedName.isNotEmpty() && normalizedName != layer.name
            )
        }
        Spacer(Modifier.height(10.dp))
        Text("Layer name", color = AstraColors.Muted, fontSize = 10.sp, fontWeight = FontWeight.Medium)
        Spacer(Modifier.height(6.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            AstraButton(
                text = if (layer.enabled) "Disable layer" else "Enable layer",
                onClick = onToggleEnabled,
                primary = false,
                modifier = Modifier.weight(1f)
            )
            AstraButton(
                text = "Delete",
                onClick = { confirmDelete = true },
                primary = false
            )
        }
        if (confirmDelete) {
            Spacer(Modifier.height(8.dp))
            Text("Delete ${layer.name}? This removes it from the current unsaved session.", color = AstraColors.Muted, fontSize = 10.sp)
            Spacer(Modifier.height(6.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                AstraButton(
                    text = "Confirm delete",
                    onClick = { confirmDelete = false; onDelete() },
                    modifier = Modifier.weight(1f)
                )
                AstraButton("Cancel", { confirmDelete = false }, primary = false)
            }
        }
        Spacer(Modifier.height(10.dp))
        BasicTextField(
            value = draftName,
            onValueChange = { draftName = it },
            singleLine = true,
            textStyle = TextStyle(color = AstraColors.Text, fontSize = 13.sp),
            cursorBrush = SolidColor(AstraColors.AccentBright),
            modifier = Modifier.fillMaxWidth()
                .clip(RoundedCornerShape(10.dp))
                .background(AstraColors.Elevated)
                .border(1.dp, AstraColors.Border, RoundedCornerShape(10.dp))
                .padding(horizontal = 12.dp, vertical = 12.dp)
        )
    }
}
