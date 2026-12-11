package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.components.AstraBottomBar
import com.toxxictech.astra.ui.components.AstraButton
import com.toxxictech.astra.ui.components.AstraDestination
import com.toxxictech.astra.ui.components.AstraPage
import com.toxxictech.astra.ui.components.SectionHeading
import com.toxxictech.astra.ui.components.StatusLabel
import com.toxxictech.astra.ui.components.SurfaceCard
import com.toxxictech.astra.ui.model.CompositionSettings
import com.toxxictech.astra.ui.theme.AstraColors

@Composable
fun ProjectsScreen(
    recentComposition: CompositionSettings?,
    onCreateComposition: () -> Unit,
    onOpenRecent: () -> Unit,
    onNavigate: (AstraDestination) -> Unit
) {
    var query by remember { mutableStateOf("") }
    val matches = recentComposition?.takeIf { it.name.contains(query.trim(), ignoreCase = true) }

    AstraPage(
        title = "Projects",
        subtitle = "YOUR CREATIVE WORKSPACE",
        actions = { AstraButton("＋ New", onCreateComposition) }
    ) {
        Column(Modifier.fillMaxSize()) {
            Column(
                Modifier.weight(1f).verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    SectionHeading("Project library", "SESSION ONLY")
                    BasicTextField(
                        value = query,
                        onValueChange = { query = it },
                        singleLine = true,
                        textStyle = androidx.compose.ui.text.TextStyle(color = AstraColors.Text, fontSize = 13.sp),
                        cursorBrush = SolidColor(AstraColors.AccentBright),
                        decorationBox = { inner ->
                            Row(
                                Modifier.fillMaxWidth()
                                    .clip(RoundedCornerShape(12.dp))
                                    .background(AstraColors.Surface)
                                    .border(1.dp, AstraColors.Border, RoundedCornerShape(12.dp))
                                    .padding(horizontal = 14.dp, vertical = 14.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text("⌕", color = AstraColors.Muted, fontSize = 18.sp)
                                Spacer(Modifier.width(9.dp))
                                Box(Modifier.weight(1f)) {
                                    if (query.isEmpty()) Text("Search this session", color = AstraColors.Subtle, fontSize = 13.sp)
                                    inner()
                                }
                                if (query.isNotEmpty()) {
                                    AstraButton("Clear", { query = "" }, primary = false)
                                }
                            }
                        }
                    )
                }

                if (matches == null) {
                    SurfaceCard(Modifier.fillMaxWidth()) {
                        Column(
                            Modifier.fillMaxWidth().heightIn(min = 170.dp),
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.Center
                        ) {
                            Text(if (recentComposition == null) "No projects in this session" else "No matching projects", color = AstraColors.Text, fontSize = 14.sp, fontWeight = FontWeight.SemiBold)
                            Spacer(Modifier.height(6.dp))
                            Text(
                                if (recentComposition == null) "Create a composition to start your project library." else "Try another project name.",
                                color = AstraColors.Muted,
                                fontSize = 11.sp
                            )
                            Spacer(Modifier.height(14.dp))
                            if (recentComposition == null) AstraButton("Create composition", onCreateComposition)
                        }
                    }
                } else {
                    SurfaceCard(Modifier.fillMaxWidth()) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                                Text(matches.name, color = AstraColors.Text, fontSize = 15.sp, fontWeight = FontWeight.SemiBold)
                                Text("${matches.width} × ${matches.height}  ·  ${matches.frameRate} FPS", color = AstraColors.Muted, fontSize = 11.sp)
                                Text("${matches.durationSeconds}s  ·  Current session", color = AstraColors.AccentBright, fontSize = 10.sp)
                            }
                            AstraButton("Open", onOpenRecent)
                        }
                        Spacer(Modifier.height(12.dp))
                        StatusLabel("IN MEMORY · NOT SAVED", AstraColors.Orange)
                    }
                }

                SurfaceCard(Modifier.fillMaxWidth()) {
                    SectionHeading("Storage status")
                    Spacer(Modifier.height(7.dp))
                    Text(
                        "Projects are currently held in memory only. Closing the app will discard this session until persistent project storage is implemented.",
                        color = AstraColors.Muted,
                        fontSize = 11.sp,
                        lineHeight = 17.sp
                    )
                }
            }
            AstraBottomBar(AstraDestination.PROJECTS, onNavigate)
        }
    }
}
