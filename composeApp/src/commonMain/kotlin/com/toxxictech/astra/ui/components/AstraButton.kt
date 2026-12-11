package com.toxxictech.astra.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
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

@Composable
fun AstraButton(
    text: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    primary: Boolean = true,
    enabled: Boolean = true
) {
    val background = if (primary) AstraColors.Accent else AstraColors.Elevated
    val foreground = if (primary) Color(0xFF06201D) else AstraColors.Text
    Row(
        modifier.heightIn(min = 48.dp).background(
            if (enabled) background else AstraColors.Elevated,
            RoundedCornerShape(12.dp)
        ).clickable(enabled = enabled, onClick = onClick).padding(horizontal = 18.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.Center
    ) {
        Text(text, color = if (enabled) foreground else AstraColors.Muted, fontSize = 14.sp)
    }
}
