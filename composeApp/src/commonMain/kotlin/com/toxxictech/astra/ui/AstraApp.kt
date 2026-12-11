package com.toxxictech.astra.ui

import androidx.compose.runtime.*
import com.toxxictech.astra.ui.components.AstraDestination
import com.toxxictech.astra.ui.model.CompositionSettings
import com.toxxictech.astra.ui.model.EditorLayer
import com.toxxictech.astra.ui.model.LayerKind
import com.toxxictech.astra.ui.model.removeLayer
import com.toxxictech.astra.ui.model.toggleLayerEnabled
import com.toxxictech.astra.ui.screens.AssetsScreen
import com.toxxictech.astra.ui.screens.EditorScreen
import com.toxxictech.astra.ui.screens.HomeScreen
import com.toxxictech.astra.ui.screens.NewCompositionScreen
import com.toxxictech.astra.ui.screens.ProjectsScreen
import com.toxxictech.astra.ui.screens.SettingsScreen
import com.toxxictech.astra.ui.theme.AstraTheme

private enum class AppRoute { HOME, PROJECTS, ASSETS, SETTINGS, NEW_COMPOSITION, EDITOR }

@Composable
fun AstraApp() {
    var route by remember { mutableStateOf(AppRoute.HOME) }
    var composition by remember { mutableStateOf(CompositionSettings()) }
    var layers by remember { mutableStateOf(emptyList<EditorLayer>()) }
    var selectedLayerId by remember { mutableStateOf<String?>(null) }
    var nextLayerId by remember { mutableStateOf(1) }
    var hasComposition by remember { mutableStateOf(false) }

    val navigate: (AstraDestination) -> Unit = { destination ->
        route = when (destination) {
            AstraDestination.HOME -> AppRoute.HOME
            AstraDestination.PROJECTS -> AppRoute.PROJECTS
            AstraDestination.ASSETS -> AppRoute.ASSETS
            AstraDestination.SETTINGS -> AppRoute.SETTINGS
        }
    }

    AstraTheme {
        when (route) {
            AppRoute.HOME -> HomeScreen(
                recentComposition = composition.takeIf { hasComposition },
                onCreateComposition = { route = AppRoute.NEW_COMPOSITION },
                onOpenRecent = { route = AppRoute.EDITOR },
                onNavigate = navigate
            )
            AppRoute.PROJECTS -> ProjectsScreen(
                recentComposition = composition.takeIf { hasComposition },
                onCreateComposition = { route = AppRoute.NEW_COMPOSITION },
                onOpenRecent = { route = AppRoute.EDITOR },
                onNavigate = navigate
            )
            AppRoute.ASSETS -> AssetsScreen(onNavigate = navigate)
            AppRoute.SETTINGS -> SettingsScreen(onNavigate = navigate)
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
                onRenameLayer = { id, name ->
                    layers = layers.map { layer -> if (layer.id == id) layer.copy(name = name) else layer }
                },
                onToggleLayer = { id -> layers = layers.toggleLayerEnabled(id) },
                onDeleteLayer = { id ->
                    layers = layers.removeLayer(id)
                    if (selectedLayerId == id) selectedLayerId = null
                },
                onAddLayer = { kind ->
                    val layer = EditorLayer(
                        id = "layer-$nextLayerId",
                        name = "${kind.label} ${layers.count { it.kind == kind } + 1}",
                        kind = kind
                    )
                    nextLayerId += 1
                    layers = listOf(layer) + layers
                    selectedLayerId = layer.id
                }
            )
        }
    }
}
