package com.agromate.app.widgets

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil3.compose.AsyncImage
import com.agromate.app.models.Plant
import com.agromate.app.utils.Config
import com.agromate.app.utils.formatDecimals
import com.agromate.app.utils.formatTimestamp

@Composable
fun AgrosmartMetricsCard(
    metrics: Map<String, Any?>?,
    plant: Plant,
    id: String,
    modifier: Modifier = Modifier,
) {
    if (metrics == null) {
        Box(modifier = modifier.padding(20.dp)) {
            Column {
                Text(plant.name, fontSize = 26.sp, fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F))
                Spacer(Modifier.height(4.dp))
                Text("No data available", fontSize = 14.sp, color = Color.Gray, fontWeight = FontWeight.Medium)
            }
        }
        return
    }

    val temperature = (metrics["temperature"] as? Number)?.toDouble()
    val humidity = (metrics["humidity"] as? Number)?.toDouble()
    val timestamp = metrics["_time"]?.toString() ?: ""
    val suffix = if (id.length >= 12) id.substring(8, 12) else id

    Row(modifier = modifier.padding(20.dp), verticalAlignment = Alignment.Top) {
        AsyncImage(
            model = "${Config.API_URL}/plants/${plant.image}",
            contentDescription = plant.name,
            contentScale = ContentScale.Crop,
            modifier = Modifier.size(80.dp),
        )
        Spacer(Modifier.width(16.dp))
        Column {
            Text("${plant.name} - $suffix", fontSize = 24.sp, fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F))
            Row {
                if (temperature != null) {
                    MetricBox(title = "Temperature", value = "${temperature.formatDecimals(2)}", unit = "°C")
                    Spacer(Modifier.width(24.dp))
                }
                if (humidity != null) {
                    MetricBox(title = "Humidity", value = "${humidity.formatDecimals(2)}", unit = "%")
                }
            }
            Spacer(Modifier.height(8.dp))
            Text(
                "Last updated: ${formatTimestamp(timestamp)}",
                fontSize = 12.sp,
                color = Color.Gray.copy(alpha = 0.7f),
                fontStyle = FontStyle.Italic,
            )
        }
    }
}

@Composable
fun MetricBox(title: String, value: String, unit: String) {
    Column {
        Spacer(Modifier.height(4.dp))
        Text(title, fontSize = 18.sp, color = Color.Gray, fontWeight = FontWeight.Medium)
        Spacer(Modifier.height(4.dp))
        Text("$value $unit", fontSize = 16.sp, color = Color.DarkGray, fontWeight = FontWeight.SemiBold)
    }
}
