package com.toxxictech.astra.ui

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

class CompositionPresetTest {
    @Test
    fun presetsHavePositiveDimensions() {
        CompositionPreset.entries.forEach { preset ->
            assertTrue(preset.width > 0)
            assertTrue(preset.height > 0)
        }
    }

    @Test
    fun landscapeAndPortraitDimensionsAreCorrect() {
        assertEquals(1920 to 1080, CompositionPreset.dimensions(CompositionPreset.LANDSCAPE))
        assertEquals(1080 to 1920, CompositionPreset.dimensions(CompositionPreset.PORTRAIT))
    }
}
