package com.agromate.app.views.plantcaresettings

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavController
import com.agromate.app.models.Plant
import com.agromate.app.navigation.MainRoute
import com.agromate.app.navigation.NavigationState
import com.agromate.app.widgets.ColorPickerSelector
import com.agromate.app.widgets.RangeSliderCard
import com.agromate.app.widgets.SliderCard

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PlantCareSettingsScreen(
    navController: NavController,
    viewModel: PlantCareSettingsViewModel = viewModel {
        PlantCareSettingsViewModel(
            plant = NavigationState.selectedPlant ?: Plant(),
            macAddress = NavigationState.pairingMacAddress ?: "",
            espPassword = NavigationState.pairingEspPassword ?: "",
        )
    }
) {
    val state by viewModel.state.collectAsStateWithLifecycle()
    val username by viewModel.username.collectAsStateWithLifecycle()
    val message by viewModel.message.collectAsStateWithLifecycle()
    val navigateToMain by viewModel.navigateToMain.collectAsStateWithLifecycle()

    LaunchedEffect(navigateToMain) {
        if (navigateToMain) {
            viewModel.onNavigated()
            navController.navigate(MainRoute) { popUpTo(0) { inclusive = true } }
        }
    }

    message?.let { (title, msg) ->
        AlertDialog(
            onDismissRequest = { viewModel.clearMessage() },
            title = { Text(title) },
            text = { Text(msg) },
            confirmButton = { TextButton(onClick = { viewModel.clearMessage() }) { Text("OK") } }
        )
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {},
                navigationIcon = {
                    IconButton(onClick = {
                        if (viewModel.espPassword.isEmpty()) navController.popBackStack()
                        else navController.navigate(MainRoute) { popUpTo(0) { inclusive = true } }
                    }) { Icon(Icons.Default.ArrowBack, contentDescription = "Back") }
                }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(16.dp)
        ) {
            // Plant header
            PlantHeader(plant = viewModel.plant, username = username)
            Spacer(Modifier.height(24.dp))

            SectionLabel("HYDRATION PARAMETERS")
            Spacer(Modifier.height(12.dp))

            // Irrigation mode switches
            Surface(shape = MaterialTheme.shapes.large, shadowElevation = 2.dp) {
                Column {
                    SwitchListTile(
                        title = "Soil moisture threshold Irrigation",
                        subtitle = "Irrigate when soil moisture is below threshold",
                        checked = !state.isTimeBasedIrrigationEnabled,
                        onCheckedChange = viewModel::toggleSoilThreshold,
                    )
                    SwitchListTile(
                        title = "Time-Based Irrigation",
                        subtitle = "Overrides threshold when active",
                        checked = state.isTimeBasedIrrigationEnabled,
                        onCheckedChange = viewModel::toggleTimeBased,
                    )
                }
            }
            Spacer(Modifier.height(12.dp))

            if (state.isTimeBasedIrrigationEnabled) {
                SliderCard(title = "Irrigation Frequency", subText = "How often to irrigate", icon = "schedule", color = Color.Blue, value = state.irrigationFrequency.toFloat(), unit = "h", min = 1f, max = 48f, onChanged = viewModel::setIrrigationFrequency)
                Spacer(Modifier.height(12.dp))
                SliderCard(title = "Irrigation Duration", subText = "Duration of each irrigation session", icon = "timer", color = Color.Blue, value = state.irrigationDuration.toFloat(), unit = "min", min = 1f, max = 60f, onChanged = viewModel::setIrrigationDuration)
            } else {
                SliderCard(title = "Soil Moisture Threshold", subText = "Irrigate when soil moisture is below threshold", icon = "water_drop", color = Color.Blue, value = state.soilMoistureThreshold.toFloat(), unit = "%", min = 0f, max = 100f, onChanged = viewModel::setSoilMoisture)
            }
            Spacer(Modifier.height(12.dp))

            Surface(shape = MaterialTheme.shapes.large, shadowElevation = 2.dp) {
                CheckboxListTile(
                    title = "Enable Daytime Irrigation",
                    checked = state.enableDaytimeIrrigation,
                    onCheckedChange = viewModel::toggleDaytimeIrrigation,
                )
            }
            Spacer(Modifier.height(12.dp))

            SliderCard(title = "Target Humidity", subText = "Optimal humidity level for the plant", icon = "air", color = Color.Blue, value = state.targetHumidity.toFloat(), unit = "%", min = 0f, max = 100f, onChanged = viewModel::setTargetHumidity)
            Spacer(Modifier.height(24.dp))

            SectionLabel("ATMOSPHERE & LIGHT")
            Spacer(Modifier.height(12.dp))

            RangeSliderCard(title = "Temperature Range", icon = "thermostat", color = Color(0xFFFF9800), valueMin = state.temperatureMin, valueMax = state.temperatureMax, unit = "°C", min = 0f, max = 50f, onMinChanged = viewModel::setTemperatureMin, onMaxChanged = viewModel::setTemperatureMax)
            Spacer(Modifier.height(12.dp))
            SliderCard(title = "Light Intensity", subText = "0 = no light, 10 = full intensity", icon = "wb_sunny", color = Color(0xFFEED20C), value = state.lightIntensity.toFloat(), unit = "/ 10", min = 0f, max = 10f, onChanged = viewModel::setLightIntensity)
            Spacer(Modifier.height(12.dp))
            SliderCard(title = "Light Duration", subText = "Hours of light per day", icon = "access_time", color = Color(0xFFEED20C), value = state.lightDuration.toFloat(), unit = "h", min = 0f, max = 24f, onChanged = viewModel::setLightDuration)
            Spacer(Modifier.height(12.dp))
            ColorPickerSelector(selectedColor = state.lightColor, onColorSelected = viewModel::setLightColor)
            Spacer(Modifier.height(48.dp))

            Button(
                onClick = { viewModel.applyChanges() },
                modifier = Modifier.fillMaxWidth(),
            ) {
                Icon(Icons.Default.Check, contentDescription = null)
                Spacer(Modifier.width(8.dp))
                Text(if (viewModel.espPassword.isEmpty()) "Update" else "Assign plant to Agrosmart")
            }
        }
    }
}

@Composable
private fun PlantHeader(plant: Plant, username: String) {
    Surface(shape = MaterialTheme.shapes.large, shadowElevation = 4.dp) {
        Row(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
            coil3.compose.AsyncImage(
                model = "${com.agromate.app.utils.Config.API_URL}/plants/${plant.image}",
                contentDescription = plant.name,
                modifier = Modifier.size(80.dp),
            )
            Spacer(Modifier.width(16.dp))
            Column(modifier = Modifier.weight(1f)) {
                if (username.isNotEmpty()) {
                    Text("${username.uppercase()}'S AGROSMART", style = MaterialTheme.typography.labelSmall, color = Color(0xFF4CAF50))
                }
                Text(plant.name, style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F)))
            }
        }
    }
}

@Composable
private fun SectionLabel(text: String) {
    Text(text, style = MaterialTheme.typography.labelSmall.copy(fontWeight = FontWeight.Bold, color = Color.Gray, letterSpacing = MaterialTheme.typography.labelSmall.letterSpacing))
}

@Composable
private fun SwitchListTile(title: String, subtitle: String, checked: Boolean, onCheckedChange: (Boolean) -> Unit) {
    Row(modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
        Column(modifier = Modifier.weight(1f)) {
            Text(title, style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F)))
            Text(subtitle, style = MaterialTheme.typography.bodySmall, color = Color.Gray)
        }
        Switch(checked = checked, onCheckedChange = onCheckedChange)
    }
}

@Composable
private fun CheckboxListTile(title: String, checked: Boolean, onCheckedChange: (Boolean) -> Unit) {
    Row(modifier = Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
        Checkbox(checked = checked, onCheckedChange = onCheckedChange)
        Spacer(Modifier.width(8.dp))
        Text(title, style = MaterialTheme.typography.titleSmall.copy(fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F)))
    }
}
