package com.toxxictech.astra.ui.model

fun List<EditorLayer>.toggleLayerEnabled(id: String): List<EditorLayer> {
    if (none { it.id == id }) return this
    return map { layer ->
        if (layer.id == id) layer.copy(enabled = !layer.enabled) else layer
    }
}

fun List<EditorLayer>.removeLayer(id: String): List<EditorLayer> {
    if (none { it.id == id }) return this
    return filterNot { it.id == id }
}
