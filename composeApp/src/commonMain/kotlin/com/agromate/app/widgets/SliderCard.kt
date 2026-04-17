package com.agromate.app.widgets

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp

@Composable
fun SliderCard(
    title: String,
    subText: String,
    icon: String,
    color: Color,
    value: Float,
    unit: String,
    min: Float = 0f,
    max: Float = 100f,
    onChanged: (Float) -> Unit,
) {
    val iconVector = iconForName(icon)
    Surface(shape = MaterialTheme.shapes.large, shadowElevation = 4.dp) {
        Column(modifier = Modifier.fillMaxWidth().padding(20.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Surface(shape = CircleShape, color = Color(0xFFE8F5E9)) {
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
                    "${value.toInt()} $unit",
                    style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold, color = color),
                )
            }
            Spacer(Modifier.height(16.dp))
            Slider(
                value = value,
                onValueChange = onChanged,
                valueRange = min..max,
                colors = SliderDefaults.colors(thumbColor = color, activeTrackColor = color),
            )
            Spacer(Modifier.height(8.dp))
            Text(subText, style = MaterialTheme.typography.bodySmall, color = Color.Gray)
        }
    }
}

internal fun iconForName(name: String): ImageVector = when (name) {
    "schedule" -> Icons.Default.Schedule
    "timer" -> Icons.Default.Timer
    "water_drop" -> Icons.Default.WaterDrop
    "air" -> Icons.Default.Air
    "thermostat" -> Icons.Default.Thermostat
    "wb_sunny" -> Icons.Default.WbSunny
    "access_time" -> Icons.Default.AccessTime
    else -> Icons.Default.Settings
}
