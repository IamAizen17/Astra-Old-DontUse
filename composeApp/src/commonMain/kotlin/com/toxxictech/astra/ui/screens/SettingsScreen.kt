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
fun SettingsScreen(onNavigate: (AstraDestination) -> Unit) {
    AstraPage("Settings", "ASTRA VIDEO EDITOR") {
        Column(Modifier.fillMaxSize()) {
            Column(
                Modifier.weight(1f).verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Text(
                    "Your workspace, your way.",
                    color = AstraColors.Text,
                    fontSize = 21.sp,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    "Preferences will become configurable as the editor services are connected.",
                    color = AstraColors.Muted,
                    fontSize = 12.sp,
                    lineHeight = 18.sp
                )
                SurfaceCard(Modifier.fillMaxWidth()) {
                    SectionHeading("Appearance")
                    Spacer(Modifier.height(8.dp))
                    Text("Dark studio theme", color = AstraColors.Text, fontSize = 13.sp)
                    Text("Near-black surfaces with Astra violet brand accents.", color = AstraColors.Muted, fontSize = 11.sp)
                    Spacer(Modifier.height(10.dp))
                    StatusLabel("CURRENT THEME")
                }
                SurfaceCard(Modifier.fillMaxWidth()) {
                    SectionHeading("Performance")
                    Spacer(Modifier.height(8.dp))
                    Text("GPU rendering and adaptive preview controls are not connected yet.", color = AstraColors.Muted, fontSize = 12.sp, lineHeight = 18.sp)
                    Spacer(Modifier.height(10.dp))
                    StatusLabel("NATIVE ENGINE PENDING")
                }
                SurfaceCard(Modifier.fillMaxWidth()) {
                    SectionHeading("Storage")
                    Spacer(Modifier.height(8.dp))
                    Text("Projects are currently held in memory for the active session. Persistent project storage is not available yet.", color = AstraColors.Muted, fontSize = 12.sp, lineHeight = 18.sp)
                    Spacer(Modifier.height(10.dp))
                    StatusLabel("LOCAL PROJECT DATABASE PENDING")
                }
                SurfaceCard(Modifier.fillMaxWidth()) {
                    SectionHeading("About Astra")
                    Spacer(Modifier.height(8.dp))
                    Text("Astra Video Editor", color = AstraColors.Text, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
                    Text("Version 0.1.0 · Made by Toxxic Tech", color = AstraColors.Muted, fontSize = 11.sp)
                }
            }
            AstraBottomBar(AstraDestination.SETTINGS, onNavigate)
        }
    }
}
