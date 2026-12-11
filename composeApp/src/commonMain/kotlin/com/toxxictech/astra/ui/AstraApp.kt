package com.toxxictech.astra.ui

import androidx.compose.runtime.*
import com.toxxictech.astra.ui.model.CompositionSettings
import com.toxxictech.astra.ui.model.EditorLayer
import com.toxxictech.astra.ui.model.LayerKind
import com.toxxictech.astra.ui.screens.EditorScreen
import com.toxxictech.astra.ui.screens.HomeScreen
import com.toxxictech.astra.ui.screens.NewCompositionScreen
import com.toxxictech.astra.ui.theme.AstraTheme

private enum class AppRoute { HOME, NEW_COMPOSITION, EDITOR }

@Composable
fun AstraApp() {
    var route by remember { mutableStateOf(AppRoute.HOME) }
    var composition by remember { mutableStateOf(CompositionSettings()) }
    var layers by remember { mutableStateOf(emptyList<EditorLayer>()) }
    var selectedLayerId by remember { mutableStateOf<String?>(null) }
    var hasComposition by remember { mutableStateOf(false) }

    AstraTheme {
        when (route) {
            AppRoute.HOME -> HomeScreen(
                recentComposition = composition.takeIf { hasComposition },
                onCreateComposition = { route = AppRoute.NEW_COMPOSITION },
                onOpenRecent = { route = AppRoute.EDITOR }
            )
            AppRoute.NEW_COMPOSITION -> NewCompositionScreen(
                onBack = { route = AppRoute.HOME },
                onCreate = {
                    composition = it
                    hasComposition = true
                    layers = emptyList()
                    selectedLayerId = null
                    route = AppRoute.EDITOR
                }
            )
            AppRoute.EDITOR -> EditorScreen(
                composition = composition,
                layers = layers,
                selectedLayerId = selectedLayerId,
                onBack = { route = AppRoute.HOME },
                onSelectLayer = { selectedLayerId = it },
                onAddLayer = { kind ->
                    val layer = EditorLayer(
                        id = "layer-${layers.size + 1}",
                        name = "${kind.label} ${layers.count { it.kind == kind } + 1}",
                        kind = kind
                    )
                    layers = listOf(layer) + layers
                    selectedLayerId = layer.id
                }
            )
        }
    }
}
