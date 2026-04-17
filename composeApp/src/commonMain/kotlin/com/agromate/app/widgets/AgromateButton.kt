package com.agromate.app.widgets

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

@Composable
fun AgromateButton(
    text: String,
    icon: String,
    color: Color,
    onClick: () -> Unit,
    modifier: Modifier = Modifier.fillMaxWidth(),
) {
    val iconVector = when (icon) {
        "water" -> Icons.Default.Star // placeholder
        "water_drop" -> Icons.Default.Star
        "edit" -> Icons.Default.Edit
        "delete" -> Icons.Default.Delete
        else -> Icons.Default.Star
    }
    Button(
        onClick = onClick,
        colors = ButtonDefaults.buttonColors(containerColor = color),
        modifier = modifier,
    ) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.Center,
        ) {
            Icon(iconVector, contentDescription = text)
            Spacer(Modifier.width(8.dp))
            Text(text)
        }
    }
}
