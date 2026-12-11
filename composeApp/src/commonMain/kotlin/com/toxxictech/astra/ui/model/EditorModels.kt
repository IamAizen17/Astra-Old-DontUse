package com.toxxictech.astra.ui.model

import com.toxxictech.astra.ui.CompositionPreset

data class CompositionSettings(
    val name: String = "Untitled Composition",
    val preset: CompositionPreset = CompositionPreset.LANDSCAPE,
    val width: Int = 1920,
    val height: Int = 1080,
    val frameRate: Int = 30,
    val durationSeconds: Int = 30
)

enum class LayerKind(val label: String) {
    FOOTAGE("Footage"),
    TEXT("Text"),
    SHAPE("Shape"),
    SOLID("Solid"),
    AUDIO("Audio"),
    ADJUSTMENT("Adjustment")
}

data class EditorLayer(
    val id: String,
    val name: String,
    val kind: LayerKind,
    val enabled: Boolean = true
)
