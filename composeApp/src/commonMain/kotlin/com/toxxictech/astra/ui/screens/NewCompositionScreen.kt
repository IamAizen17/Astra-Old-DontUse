package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.CompositionPreset
import com.toxxictech.astra.ui.components.AstraButton
import com.toxxictech.astra.ui.components.AstraPage
import com.toxxictech.astra.ui.components.SectionHeading
import com.toxxictech.astra.ui.components.SurfaceCard
import com.toxxictech.astra.ui.model.CompositionSettings
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun NewCompositionScreen(
    onBack: () -> Unit,
    onCreate: (CompositionSettings) -> Unit
) {
    var name by remember { mutableStateOf("Untitled Composition") }
    var preset by remember { mutableStateOf(CompositionPreset.LANDSCAPE) }
    var width by remember { mutableStateOf("1920") }
    var height by remember { mutableStateOf("1080") }
    var fps by remember { mutableStateOf("30") }
    var duration by remember { mutableStateOf("30") }
    val valid = name.isNotBlank() && (width.toIntOrNull() ?: 0) in 1..8192 &&
        (height.toIntOrNull() ?: 0) in 1..8192 &&
        (fps.toIntOrNull() ?: 0) in 1..120 && (duration.toIntOrNull() ?: 0) in 1..3600

    AstraPage("New composition", "DEFINE YOUR CANVAS", actions = {
        AstraButton("Back", onBack, primary = false)
    }) {
        Column(Modifier.fillMaxWidth().weight(1f)) {
            Text("Composition name", color = AstraColors.Muted, fontSize = 12.sp)
            Spacer(Modifier.height(7.dp))
            InputField(name, { name = it })
            Spacer(Modifier.height(20.dp))
            SectionHeading("Format")
            Spacer(Modifier.height(10.dp))
            Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf(
                    listOf(CompositionPreset.LANDSCAPE, CompositionPreset.PORTRAIT),
                    listOf(CompositionPreset.SOCIAL, CompositionPreset.SQUARE, CompositionPreset.CLASSIC)
                ).forEach { row ->
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        row.forEach { item ->
                            PresetChip(
                                item.label,
                                selected = preset == item,
                                modifier = Modifier.weight(1f)
                            ) {
                                preset = item
                                width = item.width.toString()
                                height = item.height.toString()
                            }
                        }
                    }
                }
            }
            Spacer(Modifier.height(18.dp))
            SectionHeading("Dimensions")
            Spacer(Modifier.height(8.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                FieldColumn("Width", width, { width = it }, Modifier.weight(1f))
                FieldColumn("Height", height, { height = it }, Modifier.weight(1f))
            }
            Spacer(Modifier.height(14.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                FieldColumn("Frame rate", fps, { fps = it }, Modifier.weight(1f))
                FieldColumn("Duration (sec)", duration, { duration = it }, Modifier.weight(1f))
            }
            Spacer(Modifier.weight(1f))
            AstraButton(
                "Create composition",
                onClick = {
                    onCreate(
                        CompositionSettings(
                            name.trim(), preset, width.toInt(), height.toInt(),
                            fps.toInt(), duration.toInt()
                        )
                    )
                },
                modifier = Modifier.fillMaxWidth(),
                enabled = valid
            )
            Spacer(Modifier.height(12.dp))
        }
    }
}

@Composable
private fun FieldColumn(
    label: String,
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    Column(modifier) {
        Text(label, color = AstraColors.Muted, fontSize = 11.sp)
        Spacer(Modifier.height(6.dp))
        InputField(value, onValueChange, numeric = true)
    }
}

@Composable
private fun InputField(
    value: String,
    onValueChange: (String) -> Unit,
    numeric: Boolean = false
) {
    SurfaceCard(Modifier.fillMaxWidth()) {
        BasicTextField(
            value = value,
            onValueChange = { candidate ->
                if (!numeric || candidate.all { it.isDigit() }) onValueChange(candidate)
            },
            singleLine = true,
            textStyle = androidx.compose.ui.text.TextStyle(
                color = AstraColors.Text,
                fontSize = 14.sp
            ),
            cursorBrush = SolidColor(AstraColors.Accent),
            modifier = Modifier.fillMaxWidth()
        )
    }
}

@Composable
private fun PresetChip(
    label: String,
    selected: Boolean,
    modifier: Modifier = Modifier,
    onClick: () -> Unit
) {
    Box(
        modifier.background(
            if (selected) AstraColors.AccentDim else AstraColors.Surface,
            RoundedCornerShape(10.dp)
        ).clickable(onClick = onClick).padding(vertical = 13.dp),
        contentAlignment = Alignment.Center
    ) {
        Text(label, color = if (selected) AstraColors.Accent else AstraColors.Text, fontSize = 12.sp)
    }
}
