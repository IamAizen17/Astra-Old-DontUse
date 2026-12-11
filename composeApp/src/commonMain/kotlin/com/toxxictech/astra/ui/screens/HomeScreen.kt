package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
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
fun HomeScreen(
    recentComposition: CompositionSettings?,
    onCreateComposition: () -> Unit,
    onOpenRecent: () -> Unit,
    onNavigate: (AstraDestination) -> Unit
) {
    AstraPage(
        title = "ASTRA",
        subtitle = "VIDEO EDITOR  /  CREATIVE WORKSPACE",
        actions = { Text("0.1.0", color = AstraColors.Muted, fontSize = 11.sp) }
    ) {
        Column(Modifier.fillMaxSize()) {
            Column(
                Modifier.weight(1f).verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(20.dp)
            ) {
                Row(
                    Modifier.fillMaxWidth().padding(top = 2.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        Text("Make every frame count.", color = AstraColors.Text, fontSize = 23.sp, fontWeight = FontWeight.SemiBold)
                        Text("A focused space for motion, video and ideas.", color = AstraColors.Muted, fontSize = 12.sp)
                    }
                    AstraButton("＋ New", onCreateComposition)
                }

                SurfaceCard(Modifier.fillMaxWidth(), color = AstraColors.Elevated) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            StatusLabel("COMPOSITION FIRST", AstraColors.AccentBright)
                            Text("Your next idea starts here.", color = AstraColors.Text, fontSize = 20.sp, fontWeight = FontWeight.SemiBold)
                            Text(
                                "Build a canvas, add layers and shape the result one frame at a time.",
                                color = AstraColors.Muted,
                                fontSize = 12.sp,
                                lineHeight = 18.sp
                            )
                        }
                        Box(
                            Modifier.size(76.dp).clip(RoundedCornerShape(20.dp)).background(AstraColors.AccentDim),
                            contentAlignment = Alignment.Center
                        ) {
                            Text("A", color = AstraColors.AccentBright, fontSize = 42.sp, fontWeight = FontWeight.Light)
                        }
                    }
                    Spacer(Modifier.height(16.dp))
                    AstraButton("Create composition", onCreateComposition, Modifier.fillMaxWidth())
                }

                Row(verticalAlignment = Alignment.CenterVertically) {
                    SectionHeading("Recent session", "NOT SAVED")
                    Spacer(Modifier.width(10.dp))
                    Text("Projects", color = AstraColors.AccentBright, fontSize = 11.sp, modifier = Modifier.clickable { onNavigate(AstraDestination.PROJECTS) })
                }
                if (recentComposition == null) {
                    SurfaceCard(Modifier.fillMaxWidth()) {
                        Column(
                            Modifier.fillMaxWidth().heightIn(min = 126.dp),
                            horizontalAlignment = Alignment.CenterHorizontally,
                            verticalArrangement = Arrangement.Center
                        ) {
                            Box(
                                Modifier.size(42.dp).clip(RoundedCornerShape(14.dp)).background(AstraColors.Elevated),
                                contentAlignment = Alignment.Center
                            ) {
                                Text("＋", color = AstraColors.AccentBright, fontSize = 24.sp)
                            }
                            Spacer(Modifier.height(12.dp))
                            Text("Nothing in the workspace yet", color = AstraColors.Text, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                            Spacer(Modifier.height(4.dp))
                            Text("Create your first composition to start building.", color = AstraColors.Muted, fontSize = 11.sp)
                        }
                    }
                } else {
                    SurfaceCard(Modifier.fillMaxWidth().clickable(onClick = onOpenRecent)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Box(
                                Modifier.size(width = 88.dp, height = 72.dp).clip(RoundedCornerShape(10.dp)).background(AstraColors.Background),
                                contentAlignment = Alignment.Center
                            ) {
                                Text("A", color = AstraColors.AccentBright, fontSize = 28.sp, fontWeight = FontWeight.Light)
                            }
                            Spacer(Modifier.width(13.dp))
                            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                                Text(recentComposition.name, color = AstraColors.Text, fontSize = 14.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
                                Text(
                                    "${recentComposition.width} × ${recentComposition.height}  ·  ${recentComposition.frameRate} FPS",
                                    color = AstraColors.Muted,
                                    fontSize = 10.sp
                                )
                                Text("${recentComposition.durationSeconds}s  ·  Current session", color = AstraColors.AccentBright, fontSize = 10.sp)
                            }
                            Text("›", color = AstraColors.Muted, fontSize = 24.sp)
                        }
                    }
                }

                SurfaceCard(Modifier.fillMaxWidth()) {
                    SectionHeading("Built for precision")
                    Spacer(Modifier.height(8.dp))
                    Text(
                        "A layer-based workspace with a dedicated viewer, timeline and contextual tools.",
                        color = AstraColors.Muted,
                        fontSize = 12.sp,
                        lineHeight = 18.sp
                    )
                }
            }
            AstraBottomBar(AstraDestination.HOME, onNavigate)
        }
    }
}
