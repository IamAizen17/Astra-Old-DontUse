package com.toxxictech.astra.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.toxxictech.astra.ui.theme.AstraColors
import com.toxxictech.astra.ui.theme.AstraCorners
import com.toxxictech.astra.ui.theme.AstraSpacing
import com.toxxictech.astra.ui.theme.AstraTypeScale

@Composable
fun AstraPage(
    title: String,
    subtitle: String? = null,
    actions: @Composable RowScope.() -> Unit = {},
    content: @Composable ColumnScope.() -> Unit
) {
    Column(
        Modifier.fillMaxSize().background(AstraColors.Background).statusBarsPadding()
            .padding(horizontal = AstraSpacing.xLarge)
    ) {
        Row(
            Modifier.fillMaxWidth().padding(top = AstraSpacing.medium, bottom = 22.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(Modifier.weight(1f)) {
                Text(title, color = AstraColors.Text, fontSize = AstraTypeScale.title)
                if (subtitle != null) {
                    Spacer(Modifier.height(4.dp))
                    Text(subtitle, color = AstraColors.Muted, fontSize = AstraTypeScale.caption)
                }
            }
            actions()
        }
        content()
    }
}

@Composable
fun SectionHeading(title: String, trailing: String? = null) {
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Text(title, color = AstraColors.Text, fontSize = AstraTypeScale.section, modifier = Modifier.weight(1f))
        if (trailing != null) Text(trailing, color = AstraColors.Muted, fontSize = AstraTypeScale.caption)
    }
}

@Composable
fun SurfaceCard(
    modifier: Modifier = Modifier,
    color: Color = AstraColors.Surface,
    content: @Composable ColumnScope.() -> Unit
) {
    Column(
        modifier.background(color, RoundedCornerShape(AstraCorners.large))
            .padding(AstraSpacing.large),
        content = content
    )
}
