package com.toxxictech.astra.ui.model

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertSame

class EditorLayerOperationsTest {
    private fun layers() = listOf(
        EditorLayer("layer-1", "Title", LayerKind.TEXT),
        EditorLayer("layer-2", "Background", LayerKind.SOLID)
    )

    @Test
    fun togglesOnlyTheRequestedLayer() {
        val updated = layers().toggleLayerEnabled("layer-2")

        assertEquals(true, updated[0].enabled)
        assertEquals(false, updated[1].enabled)
    }

    @Test
    fun removesOnlyTheRequestedLayer() {
        val updated = layers().removeLayer("layer-1")

        assertEquals(listOf("layer-2"), updated.map { it.id })
    }

    @Test
    fun unknownLayerOperationsPreserveTheOriginalList() {
        val original = layers()

        assertSame(original, original.toggleLayerEnabled("missing"))
        assertSame(original, original.removeLayer("missing"))
    }
}
