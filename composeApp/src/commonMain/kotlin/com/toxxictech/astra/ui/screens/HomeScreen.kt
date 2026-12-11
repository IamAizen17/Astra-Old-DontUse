package com.toxxictech.astra.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.*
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

private enum class HomeSection { OVERVIEW, PROJECTS }

@Composable
fun HomeScreen(
    recentComposition: CompositionSettings?,
    onCreateComposition: () -> Unit,
    onOpenRecent: () -> Unit,
    onNavigate: (AstraDestination) -> Unit
) {
    var section by remember { mutableStateOf(HomeSection.OVERVIEW) }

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
                        Text(
                            if (section == HomeSection.OVERVIEW) "Make every frame count." else "Your projects",
                            color = AstraColors.Text,
                            fontSize = 23.sp,
                            fontWeight = FontWeight.SemiBold
                        )
                        Text(
                            if (section == HomeSection.OVERVIEW) "A focused space for motion, video and ideas." else "Your local creative workspace.",
                            color = AstraColors.Muted,
                            fontSize = 12.sp
                        )
                    }
                    AstraButton("＋ New", onCreateComposition)
                }

                Row(
                    Modifier.fillMaxWidth()
                        .clip(RoundedCornerShape(12.dp))
                        .background(AstraColors.Surface)
                        .padding(4.dp),
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    HomeSection.entries.forEach { item ->
                        val active = section == item
                        Box(
                            Modifier.weight(1f)
                                .clip(RoundedCornerShape(9.dp))
                                .background(if (active) AstraColors.Raised else androidx.compose.ui.graphics.Color.Transparent)
                                .clickable { section = item }
                                .padding(vertical = 11.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                if (item == HomeSection.OVERVIEW) "Overview" else "Projects",
                                color = if (active) AstraColors.Text else AstraColors.Muted,
                                fontSize = 12.sp,
                                fontWeight = if (active) FontWeight.SemiBold else FontWeight.Normal
                            )
                        }
                    }
                }

                if (section == HomeSection.OVERVIEW) {
                    SurfaceCard(Modifier.fillMaxWidth(), color = AstraColors.Elevated) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                StatusLabel("COMPOSITION FIRST", AstraColors.AccentBright)
                                Text(
                                    "Your next idea starts here.",
                                    color = AstraColors.Text,
                                    fontSize = 20.sp,
                                    fontWeight = FontWeight.SemiBold
                                )
                                Text(
                                    "Build a canvas, add layers and shape the result one frame at a time.",
                                    color = AstraColors.Muted,
                                    fontSize = 12.sp,
                                    lineHeight = 18.sp
                                )
                            }
                            Box(
                                Modifier.size(76.dp)
                                    .clip(RoundedCornerShape(20.dp))
                                    .background(AstraColors.AccentDim),
                                contentAlignment = Alignment.Center
                            ) {
                                Text("A", color = AstraColors.AccentBright, fontSize = 42.sp, fontWeight = FontWeight.Light)
                            }
                        }
                        Spacer(Modifier.height(16.dp))
                        AstraButton("Create composition", onCreateComposition, Modifier.fillMaxWidth())
                    }

                    SectionHeading("Recent session", "NOT SAVED")
                    if (recentComposition == null) {
                        EmptyProjectCard(
                            title = "Nothing in the workspace yet",
                            description = "Create your first composition to start building."
                        )
                    } else {
                        RecentCompositionCard(recentComposition, onOpenRecent)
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
                } else {
                    SectionHeading("Project browser", "SESSION ONLY")
                    if (recentComposition == null) {
                        EmptyProjectCard(
                            title = "No project sessions",
                            description = "New compositions will appear here while this app session is active."
                        )
                    } else {
                        RecentCompositionCard(recentComposition, onOpenRecent)
                    }
                    Text(
                        "Project saving and persistent storage are not connected yet. This list does not represent saved projects.",
                        color = AstraColors.Muted,
                        fontSize = 11.sp,
                        lineHeight = 16.sp
                    )
                }
            }
            AstraBottomBar(AstraDestination.HOME, onNavigate)
        }
    }
}

@Composable
private fun EmptyProjectCard(title: String, description: String) {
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
            Text(title, color = AstraColors.Text, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
            Spacer(Modifier.height(4.dp))
            Text(description, color = AstraColors.Muted, fontSize = 11.sp)
        }
    }
}

@Composable
private fun RecentCompositionCard(composition: CompositionSettings, onOpen: () -> Unit) {
    SurfaceCard(Modifier.fillMaxWidth().clickable(onClick = onOpen)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Box(
                Modifier.size(width = 88.dp, height = 72.dp)
                    .clip(RoundedCornerShape(10.dp))
                    .background(AstraColors.Background),
                contentAlignment = Alignment.Center
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text("A", color = AstraColors.AccentBright, fontSize = 28.sp, fontWeight = FontWeight.Light)
                    Text("ASTRA", color = AstraColors.Muted, fontSize = 7.sp, letterSpacing = 1.4.sp)
                }
            }
            Spacer(Modifier.width(13.dp))
            Column(Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                Text(composition.name, color = AstraColors.Text, fontSize = 14.sp, fontWeight = FontWeight.SemiBold, maxLines = 1)
                Text(
                    "${composition.width} × ${composition.height}  ·  ${composition.frameRate} FPS",
                    color = AstraColors.Muted,
                    fontSize = 10.sp
                )
                Text(
                    "${composition.durationSeconds}s  ·  Current session",
                    color = AstraColors.AccentBright,
                    fontSize = 10.sp
                )
            }
            Text("›", color = AstraColors.Muted, fontSize = 24.sp)
        }
    }
}
