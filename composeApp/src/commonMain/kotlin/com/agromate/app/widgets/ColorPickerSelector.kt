package com.agromate.app.widgets

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Palette
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun ColorPickerSelector(
    selectedColor: Color,
    onColorSelected: (Color) -> Unit,
) {
    val colors = listOf(
        Color.White, Color.Red, Color(0xFFFFA500),
        Color.Yellow, Color.Green, Color.Blue,
        Color.Magenta, Color(0xFFFF69B4),
    )

    Surface(
        shape = MaterialTheme.shapes.large,
        shadowElevation = 2.dp,
    ) {
        Column(modifier = Modifier.fillMaxWidth().padding(20.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Surface(shape = CircleShape, color = Color(0xFFFFF8E1)) {
                    Box(modifier = Modifier.padding(8.dp)) {
                        Icon(
                            Icons.Default.Palette,
                            contentDescription = "Light Color",
                            tint = Color(0xFFF9A825),
                            modifier = Modifier.size(20.dp),
                        )
                    }
                }
                Spacer(Modifier.width(12.dp))
                Text("Light Color", style = MaterialTheme.typography.titleSmall.copy(color = Color(0xFF1E3A5F)))
            }
            Spacer(Modifier.height(16.dp))
            val rows = colors.chunked(4)
            rows.forEach { rowColors ->
                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    rowColors.forEach { color ->
                        val isSelected = selectedColor == color
                        Box(
                            modifier = Modifier
                                .size(40.dp)
                                .clip(CircleShape)
                                .background(color)
                                .then(
                                    if (isSelected) Modifier.border(3.dp, Color.DarkGray, CircleShape)
                                    else Modifier.border(1.dp, Color.LightGray, CircleShape)
                                )
                                .clickable { onColorSelected(color) }
                        )
                    }
                }
                Spacer(Modifier.height(12.dp))
            }
            Text(
                "Select the predominant color wavelength for lighting.",
                fontSize = 12.sp,
                color = Color.Gray,
            )
        }
    }
}
