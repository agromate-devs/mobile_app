package com.agromate.app.views.plantdetail

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.LightMode
import androidx.compose.material.icons.filled.Opacity
import androidx.compose.material.icons.filled.Thermostat
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavController
import coil3.compose.AsyncImage
import com.agromate.app.navigation.NavigationState
import com.agromate.app.models.Plant
import com.agromate.app.utils.Config

@Composable
fun PlantDetailScreen(
    navController: NavController,
    viewModel: PlantDetailViewModel = viewModel {
        PlantDetailViewModel(NavigationState.selectedPlant ?: Plant())
    }
) {
    val plant = viewModel.plant
    val message by viewModel.message.collectAsStateWithLifecycle()
    val messageTitle by viewModel.messageTitle.collectAsStateWithLifecycle()

    message?.let {
        AlertDialog(
            onDismissRequest = { viewModel.clearMessage() },
            title = { Text(messageTitle) },
            text = { Text(it) },
            confirmButton = { TextButton(onClick = { viewModel.clearMessage() }) { Text("OK") } }
        )
    }

    Scaffold { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState())
        ) {
            Box(modifier = Modifier.fillMaxWidth().height(290.dp)) {
                AsyncImage(
                    model = "${Config.API_URL}/plants/${plant.image}",
                    contentDescription = plant.name,
                    contentScale = ContentScale.Crop,
                    modifier = Modifier.fillMaxSize(),
                )
                IconButton(
                    onClick = { navController.popBackStack() },
                    modifier = Modifier.align(Alignment.TopStart).padding(15.dp)
                ) {
                    Surface(shape = MaterialTheme.shapes.medium, color = Color.White.copy(alpha = 0.8f)) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "Back", tint = Color.Black, modifier = Modifier.padding(4.dp))
                    }
                }
                FloatingActionButton(
                    onClick = { viewModel.addToWishlist() },
                    modifier = Modifier.align(Alignment.BottomEnd).padding(10.dp),
                    containerColor = Color(0xFFE74C3C),
                ) {
                    Icon(Icons.Default.Favorite, contentDescription = "Add to wishlist", tint = Color.White)
                }
            }

            Box(modifier = Modifier.padding(start = 24.dp, top = 24.dp, end = 24.dp, bottom = 12.dp)) {
                Text("Image Copyright: ${plant.imageCopyright}", style = MaterialTheme.typography.bodySmall)
            }

            Column(modifier = Modifier.padding(start = 24.dp, end = 24.dp, bottom = 24.dp)) {
                Text(plant.name, style = MaterialTheme.typography.headlineLarge.copy(fontWeight = FontWeight.Bold))
                Spacer(Modifier.height(8.dp))
                Text("Description", style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold))
                Spacer(Modifier.height(12.dp))
                Text(plant.description, style = MaterialTheme.typography.bodyMedium)
                Spacer(Modifier.height(24.dp))

                Text("Characteristics", style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold))
                Spacer(Modifier.height(16.dp))

                CharacteristicCard(icon = Icons.Default.Thermostat, iconColor = Color(0xFFFF9800), label = "Temperature", value = "${plant.temperatureMin}°C - ${plant.temperatureMax}°C")
                Spacer(Modifier.height(12.dp))
                CharacteristicCard(icon = Icons.Default.Opacity, iconColor = Color(0xFF2196F3), label = "Humidity", value = "${plant.humidity}%")
                Spacer(Modifier.height(12.dp))
                val lightColor = plant.getLightColor()
                CharacteristicCard(icon = Icons.Default.LightMode, iconColor = lightColor.color, label = "Light color", value = lightColor.name)
                Spacer(Modifier.height(24.dp))

                Row(modifier = Modifier.fillMaxWidth()) {
                    Button(
                        onClick = {},
                        modifier = Modifier.weight(1f),
                        colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF2ECC71)),
                    ) { Text("Buy seeds") }
                    Spacer(Modifier.width(12.dp))
                    Button(
                        onClick = {
                            NavigationState.selectedPlant = plant
                            navController.navigate("pairing")
                        },
                        modifier = Modifier.weight(1f),
                    ) { Text("Plant") }
                }
            }
        }
    }
}

@Composable
private fun CharacteristicCard(icon: ImageVector, iconColor: Color, label: String, value: String) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = MaterialTheme.shapes.small,
        color = MaterialTheme.colorScheme.surfaceVariant,
    ) {
        Row(modifier = Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
            Icon(icon, contentDescription = label, tint = iconColor, modifier = Modifier.size(28.dp))
            Spacer(Modifier.width(16.dp))
            Column {
                Text(label, style = MaterialTheme.typography.labelMedium)
                Text(value, style = MaterialTheme.typography.bodyMedium.copy(fontWeight = FontWeight.Medium))
            }
        }
    }
}
