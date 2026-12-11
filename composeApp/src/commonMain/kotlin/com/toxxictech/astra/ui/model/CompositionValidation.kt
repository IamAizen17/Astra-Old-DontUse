package com.toxxictech.astra.ui.model

fun CompositionSettings.validate(): String? = when {
    name.isBlank() -> "Enter a composition name."
    width !in 1..8192 -> "Width must be between 1 and 8192 pixels."
    height !in 1..8192 -> "Height must be between 1 and 8192 pixels."
    frameRate !in 1..120 -> "Frame rate must be between 1 and 120 FPS."
    durationSeconds !in 1..3600 -> "Duration must be between 1 second and 1 hour."
    else -> null
}
