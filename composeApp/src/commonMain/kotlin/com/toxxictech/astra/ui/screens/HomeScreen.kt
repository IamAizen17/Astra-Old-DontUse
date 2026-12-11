package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.components.AstraButton
import com.toxxictech.astra.ui.components.AstraPage
import com.toxxictech.astra.ui.components.SectionHeading
import com.toxxictech.astra.ui.components.SurfaceCard
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun HomeScreen(onCreateComposition: () -> Unit, onOpenRecent: () -> Unit) {
    AstraPage(
        title = "Astra",
        subtitle = "MOTION DESIGN WORKSPACE",
        actions = { Text("0.1.0", color = AstraColors.Muted, fontSize = 11.sp) }
    ) {
        Column(Modifier.fillMaxWidth().weight(1f)) {
            SurfaceCard(
                Modifier.fillMaxWidth(),
                color = AstraColors.Elevated
            ) {
                Text("CREATE SOMETHING", color = AstraColors.Accent, fontSize = 10.sp)
                Spacer(Modifier.height(9.dp))
                Text("Your next idea starts here.", color = AstraColors.Text, fontSize = 22.sp)
                Spacer(Modifier.height(7.dp))
                Text(
                    "Build compositions, animate layers, and shape every frame.",
                    color = AstraColors.Muted,
                    fontSize = 13.sp
                )
                Spacer(Modifier.height(18.dp))
                AstraButton("New composition", onCreateComposition, Modifier.fillMaxWidth())
            }
            Spacer(Modifier.height(28.dp))
            SectionHeading("Recent projects", "All projects")
            Spacer(Modifier.height(12.dp))
            SurfaceCard(Modifier.fillMaxWidth()) {
                Box(
                    Modifier.fillMaxWidth().height(132.dp),
                    contentAlignment = Alignment.Center
                ) {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Box(
                            Modifier.size(38.dp).background(
                                AstraColors.Elevated,
                                RoundedCornerShape(12.dp)
                            ),
                            contentAlignment = Alignment.Center
                        ) { Text("A", color = AstraColors.Accent, fontSize = 20.sp) }
                        Spacer(Modifier.height(10.dp))
                        Text("No projects yet", color = AstraColors.Text, fontSize = 14.sp)
                        Text("Create a composition to get started", color = AstraColors.Muted, fontSize = 12.sp)
                    }
                }
            }
            Spacer(Modifier.weight(1f))
            Row(
                Modifier.fillMaxWidth().padding(vertical = 14.dp),
                horizontalArrangement = Arrangement.SpaceAround
            ) {
                Text("Home", color = AstraColors.Accent, fontSize = 12.sp)
                Text("Assets", color = AstraColors.Muted, fontSize = 12.sp)
                Text("Settings", color = AstraColors.Muted, fontSize = 12.sp)
            }
        }
    }
}
