package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.components.AstraBottomBar
import com.toxxictech.astra.ui.components.AstraDestination
import com.toxxictech.astra.ui.components.AstraPage
import com.toxxictech.astra.ui.components.SectionHeading
import com.toxxictech.astra.ui.components.StatusLabel
import com.toxxictech.astra.ui.components.SurfaceCard
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun AssetsScreen(onNavigate: (AstraDestination) -> Unit) {
    AstraPage("Assets", "MEDIA, EFFECTS & RESOURCES") {
        Column(Modifier.fillMaxSize()) {
            Column(
                Modifier.weight(1f).verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Text(
                    "Everything for your next composition.",
                    color = AstraColors.Text,
                    fontSize = 21.sp,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    "Project assets and reusable libraries will live here.",
                    color = AstraColors.Muted,
                    fontSize = 12.sp
                )
                AssetSection("Project media", "Video, audio, images and generated assets.", "IMPORT NOT CONNECTED")
                AssetSection("Effects library", "Native effects and compatible effect packages.", "EFFECT ENGINE PENDING")
                AssetSection("AI models", "Model availability and device execution capability.", "AI RUNTIME PENDING")
                AssetSection("Plugins", "Installed extensions and compatibility details.", "PLUGIN SYSTEM PENDING")
            }
            AstraBottomBar(AstraDestination.ASSETS, onNavigate)
        }
    }
}

@Composable
private fun AssetSection(title: String, detail: String, state: String) {
    SurfaceCard(Modifier.fillMaxWidth()) {
        SectionHeading(title)
        Spacer(Modifier.height(6.dp))
        Text(detail, color = AstraColors.Muted, fontSize = 12.sp, lineHeight = 17.sp)
        Spacer(Modifier.height(12.dp))
        StatusLabel(state)
    }
}
