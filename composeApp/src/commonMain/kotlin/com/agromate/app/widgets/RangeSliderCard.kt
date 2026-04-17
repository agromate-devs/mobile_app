package com.agromate.app.widgets

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp

@Composable
fun RangeSliderCard(
    title: String,
    icon: String,
    color: Color,
    valueMin: Float,
    valueMax: Float,
    unit: String,
    min: Float = 0f,
    max: Float = 100f,
    onMinChanged: (Float) -> Unit,
    onMaxChanged: (Float) -> Unit,
) {
    val iconVector = iconForName(icon)
    Surface(shape = MaterialTheme.shapes.large, shadowElevation = 4.dp) {
        Column(modifier = Modifier.fillMaxWidth().padding(20.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Surface(shape = CircleShape, color = Color(0xFFFFF3E0)) {
                    Box(Modifier.padding(8.dp)) {
                        Icon(iconVector, contentDescription = title, tint = color, modifier = Modifier.size(20.dp))
                    }
                }
                Spacer(Modifier.width(12.dp))
                Text(
                    title,
                    modifier = Modifier.weight(1f),
                    style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F)),
                )
                Text(
                    "${valueMin.toInt()} - ${valueMax.toInt()}$unit",
                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold, color = color),
                )
            }
            Spacer(Modifier.height(16.dp))
            RangeSlider(
                value = valueMin..valueMax,
                onValueChange = { range ->
                    onMinChanged(range.start)
                    onMaxChanged(range.endInclusive)
                },
                valueRange = min..max,
                colors = SliderDefaults.colors(thumbColor = color, activeTrackColor = color),
            )
            Spacer(Modifier.height(8.dp))
            Text("Optimal range for healthy plant development.", style = MaterialTheme.typography.bodySmall, color = Color.Gray)
        }
    }
}
