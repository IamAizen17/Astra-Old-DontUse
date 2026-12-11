package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.CompositionPreset
import com.toxxictech.astra.ui.components.AstraButton
import com.toxxictech.astra.ui.components.AstraPage
import com.toxxictech.astra.ui.components.SectionHeading
import com.toxxictech.astra.ui.components.SurfaceCard
import com.toxxictech.astra.ui.model.CompositionSettings
import com.toxxictech.astra.ui.model.validate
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

    val settings = CompositionSettings(
        name = name.trim(),
        preset = preset,
        width = width.toIntOrNull() ?: 0,
        height = height.toIntOrNull() ?: 0,
        frameRate = fps.toIntOrNull() ?: 0,
        durationSeconds = duration.toIntOrNull() ?: 0
    )
    val validation = settings.validate()

    AstraPage("New composition", "SET UP YOUR CANVAS", actions = {
        AstraButton("Cancel", onBack, primary = false)
    }) {
        Column(Modifier.weight(1f)) {
            Column(
                Modifier.weight(1f).verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(18.dp)
            ) {
                SurfaceCard(Modifier.fillMaxWidth()) {
                    Text("COMPOSITION NAME", color = AstraColors.Muted, fontSize = 10.sp, letterSpacing = 1.2.sp)
                    Spacer(Modifier.height(9.dp))
                    InputField(name, { name = it })
                }

                Column {
                    SectionHeading("Format", "PRESETS")
                    Spacer(Modifier.height(10.dp))
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        listOf(
                            listOf(CompositionPreset.LANDSCAPE, CompositionPreset.PORTRAIT),
                            listOf(CompositionPreset.SQUARE, CompositionPreset.SOCIAL, CompositionPreset.CLASSIC),
                            listOf(CompositionPreset.CUSTOM)
                        ).forEach { row ->
                            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                row.forEach { item ->
                                    PresetChip(
                                        item.label,
                                        dimensions = if (item == CompositionPreset.CUSTOM) "Manual" else "${item.width} × ${item.height}",
                                        selected = preset == item,
                                        modifier = Modifier.weight(1f)
                                    ) {
                                        preset = item
                                        if (item != CompositionPreset.CUSTOM) {
                                            width = item.width.toString()
                                            height = item.height.toString()
                                        }
                                    }
                                }
                                if (row.size == 1) Spacer(Modifier.weight(2f))
                            }
                        }
                    }
                }

                Column {
                    SectionHeading("Dimensions", "PIXELS")
                    Spacer(Modifier.height(9.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        FieldColumn("Width", width, { width = it; preset = CompositionPreset.CUSTOM }, Modifier.weight(1f))
                        FieldColumn("Height", height, { height = it; preset = CompositionPreset.CUSTOM }, Modifier.weight(1f))
                    }
                }

                Column {
                    SectionHeading("Timing", "COMPOSITION SETTINGS")
                    Spacer(Modifier.height(9.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        FieldColumn("Frame rate", fps, { fps = it }, Modifier.weight(1f), suffix = "FPS")
                        FieldColumn("Duration", duration, { duration = it }, Modifier.weight(1f), suffix = "SECONDS")
                    }
                }

                SurfaceCard(Modifier.fillMaxWidth(), color = AstraColors.Elevated) {
                    SectionHeading("Composition summary")
                    Spacer(Modifier.height(7.dp))
                    Text(
                        "${settings.width} × ${settings.height}  ·  ${settings.frameRate} FPS  ·  ${settings.durationSeconds}s",
                        color = AstraColors.Text,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.SemiBold
                    )
                    Text("Square pixels · Standard dynamic range", color = AstraColors.Muted, fontSize = 10.sp)
                }

                if (validation != null) {
                    Text(validation, color = AstraColors.Red, fontSize = 11.sp)
                }
            }
            Spacer(Modifier.height(12.dp))
            AstraButton(
                "Create composition",
                onClick = { onCreate(settings) },
                modifier = Modifier.fillMaxWidth(),
                enabled = validation == null
            )
            Spacer(Modifier.height(8.dp))
        }
    }
}

@Composable
private fun FieldColumn(
    label: String,
    value: String,
    onValueChange: (String) -> Unit,
    modifier: Modifier = Modifier,
    suffix: String? = null
) {
    Column(modifier) {
        Text(label, color = AstraColors.Muted, fontSize = 11.sp)
        Spacer(Modifier.height(7.dp))
        InputField(value, onValueChange, numeric = true, suffix = suffix)
    }
}

@Composable
private fun InputField(
    value: String,
    onValueChange: (String) -> Unit,
    numeric: Boolean = false,
    suffix: String? = null
) {
    Row(
        Modifier.fillMaxWidth()
            .clip(RoundedCornerShape(12.dp))
            .background(AstraColors.Elevated)
            .border(1.dp, AstraColors.Border, RoundedCornerShape(12.dp))
            .padding(horizontal = 13.dp, vertical = 14.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        BasicTextField(
            value = value,
            onValueChange = { candidate ->
                if (!numeric || candidate.all { it.isDigit() }) onValueChange(candidate)
            },
            singleLine = true,
            textStyle = androidx.compose.ui.text.TextStyle(
                color = AstraColors.Text,
                fontSize = 14.sp,
                fontWeight = FontWeight.Medium
            ),
            cursorBrush = SolidColor(AstraColors.AccentBright),
            keyboardOptions = KeyboardOptions(
                keyboardType = if (numeric) KeyboardType.Number else KeyboardType.Text
            ),
            modifier = Modifier.weight(1f)
        )
        if (suffix != null) {
            Text(suffix, color = AstraColors.Muted, fontSize = 9.sp, fontWeight = FontWeight.Medium)
        }
    }
}

@Composable
private fun PresetChip(
    label: String,
    dimensions: String,
    selected: Boolean,
    modifier: Modifier = Modifier,
    onClick: () -> Unit
) {
    val shape = RoundedCornerShape(12.dp)
    Column(
        modifier.clip(shape)
            .background(if (selected) AstraColors.AccentDim else AstraColors.Surface)
            .border(1.dp, if (selected) AstraColors.Accent else AstraColors.Border, shape)
            .clickable(onClick = onClick)
            .padding(horizontal = 10.dp, vertical = 12.dp),
        horizontalAlignment = Alignment.Start,
        verticalArrangement = Arrangement.spacedBy(4.dp)
    ) {
        Text(label, color = if (selected) AstraColors.AccentBright else AstraColors.Text, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
        Text(dimensions, color = AstraColors.Muted, fontSize = 9.sp, maxLines = 1)
    }
}
