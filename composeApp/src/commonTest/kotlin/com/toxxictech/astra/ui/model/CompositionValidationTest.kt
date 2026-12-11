package com.toxxictech.astra.ui.model

import com.toxxictech.astra.ui.CompositionPreset
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNull

class CompositionValidationTest {
    private fun validSettings() = CompositionSettings(
        name = "Test",
        preset = CompositionPreset.LANDSCAPE,
        width = 1920,
        height = 1080,
        frameRate = 30,
        durationSeconds = 30
    )

    @Test
    fun acceptsValidCompositionSettings() {
        assertNull(validSettings().validate())
    }

    @Test
    fun rejectsBlankName() {
        assertEquals("Enter a composition name.", validSettings().copy(name = " ").validate())
    }

    @Test
    fun rejectsOutOfRangeDimensions() {
        assertEquals(
            "Width must be between 1 and 8192 pixels.",
            validSettings().copy(width = 0).validate()
        )
        assertEquals(
            "Height must be between 1 and 8192 pixels.",
            validSettings().copy(height = 8193).validate()
        )
    }

    @Test
    fun rejectsInvalidFrameRateAndDuration() {
        assertEquals(
            "Frame rate must be between 1 and 120 FPS.",
            validSettings().copy(frameRate = 121).validate()
        )
        assertEquals(
            "Duration must be between 1 second and 1 hour.",
            validSettings().copy(durationSeconds = 0).validate()
        )
    }
}
