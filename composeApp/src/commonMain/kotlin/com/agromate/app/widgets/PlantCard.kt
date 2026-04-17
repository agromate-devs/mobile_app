package com.agromate.app.widgets

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.outlined.StarOutline
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil3.compose.AsyncImage
import com.agromate.app.models.Plant
import com.agromate.app.utils.Config

@Composable
fun PlantSearchCard(plant: Plant, onClick: () -> Unit) {
    Surface(onClick = onClick) {
        Row(
            modifier = Modifier.fillMaxWidth().padding(20.dp),
            verticalAlignment = Alignment.Top,
        ) {
            AsyncImage(
                model = "${Config.API_URL}/plants/${plant.image}",
                contentDescription = plant.name,
                contentScale = ContentScale.Crop,
                modifier = Modifier.size(70.dp),
            )
            Spacer(Modifier.width(16.dp))
            Column(modifier = Modifier.weight(1f)) {
                Text(plant.name, fontSize = 26.sp, fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F))
                Spacer(Modifier.height(4.dp))
                Text("Difficulty", fontSize = 18.sp, color = Color.Gray, fontWeight = FontWeight.Medium)
                Spacer(Modifier.height(4.dp))
                Row {
                    repeat(5) { index ->
                        Icon(
                            imageVector = if (index < plant.difficultyLevel) Icons.Filled.Star else Icons.Outlined.StarOutline,
                            contentDescription = null,
                            tint = if (index < plant.difficultyLevel) Color(0xFFFFC107) else Color.Gray,
                            modifier = Modifier.size(26.dp),
                        )
                        Spacer(Modifier.width(4.dp))
                    }
                }
                Spacer(Modifier.height(4.dp))
                Text("Description", fontSize = 18.sp, color = Color.Gray, fontWeight = FontWeight.Medium)
                Spacer(Modifier.height(4.dp))
                Text(
                    plant.description,
                    fontSize = 16.sp,
                    color = Color.DarkGray,
                    fontWeight = FontWeight.Medium,
                    maxLines = 3,
                    overflow = TextOverflow.Ellipsis,
                )
            }
        }
    }
}
