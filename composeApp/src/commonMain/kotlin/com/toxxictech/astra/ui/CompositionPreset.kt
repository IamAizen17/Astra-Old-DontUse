package com.toxxictech.astra.ui

enum class CompositionPreset(
    val label: String,
    val width: Int,
    val height: Int
) {
    LANDSCAPE("16:9", 1920, 1080),
    PORTRAIT("9:16", 1080, 1920),
    SQUARE("1:1", 1080, 1080),
    SOCIAL("4:5", 1080, 1350),
    CLASSIC("4:3", 1440, 1080),
    CUSTOM("Custom", 1920, 1080);

    companion object {
        fun dimensions(preset: CompositionPreset): Pair<Int, Int> =
            preset.width to preset.height
    }
}
