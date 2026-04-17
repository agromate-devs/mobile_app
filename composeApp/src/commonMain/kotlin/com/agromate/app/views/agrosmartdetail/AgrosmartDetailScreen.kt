package com.agromate.app.views.agrosmartdetail

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavController
import coil3.compose.AsyncImage
import com.agromate.app.models.AgrosmartMetric
import com.agromate.app.models.OwnedAgrosmart
import com.agromate.app.navigation.MainRoute
import com.agromate.app.navigation.NavigationState
import com.agromate.app.utils.Config
import com.agromate.app.utils.formatTimestamp
import com.agromate.app.widgets.AgromateButton
import com.agromate.app.widgets.LineChart

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AgrosmartDetailScreen(
    navController: NavController,
    viewModel: AgrosmartDetailViewModel = viewModel {
        AgrosmartDetailViewModel(NavigationState.selectedAgrosmart ?: OwnedAgrosmart("", com.agromate.app.models.Plant()))
    }
) {
    val metrics by viewModel.metrics.collectAsStateWithLifecycle()
    val isLoading by viewModel.isLoading.collectAsStateWithLifecycle()
    val dialog by viewModel.dialog.collectAsStateWithLifecycle()
    val navigateToMain by viewModel.navigateToMain.collectAsStateWithLifecycle()

    LaunchedEffect(navigateToMain) {
        if (navigateToMain) {
            viewModel.onNavigated()
            navController.navigate(MainRoute) { popUpTo(0) { inclusive = true } }
        }
    }

    // Dialogs
    when (val d = dialog) {
        is AgrosmartDetailDialog.ControlAction -> {
            ControlActionDialog(
                isHydrate = d.isHydrate,
                onConfirm = { duration -> viewModel.confirmControl(d.isHydrate, duration) },
                onDismiss = { viewModel.dismissDialog() },
            )
        }
        is AgrosmartDetailDialog.Message -> {
            AlertDialog(
                onDismissRequest = { viewModel.dismissDialog() },
                title = { Text(d.title) },
                text = { Text(d.message) },
                confirmButton = { TextButton(onClick = { viewModel.dismissDialog() }) { Text("OK") } }
            )
        }
        is AgrosmartDetailDialog.ConfirmDelete -> {
            AlertDialog(
                onDismissRequest = { viewModel.dismissDialog() },
                title = { Text("Agrosmart deletion") },
                text = { Text("Are you sure to delete this Agrosmart?") },
                confirmButton = { TextButton(onClick = { viewModel.confirmDelete() }) { Text("Delete") } },
                dismissButton = { TextButton(onClick = { viewModel.dismissDialog() }) { Text("Cancel") } },
            )
        }
        else -> {}
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {},
                navigationIcon = {
                    IconButton(onClick = { navController.popBackStack() }) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "Back")
                    }
                }
            )
        }
    ) { padding ->
        if (isLoading) {
            Box(Modifier.fillMaxSize().padding(padding), contentAlignment = Alignment.Center) {
                CircularProgressIndicator()
            }
        } else {
            Column(modifier = Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(horizontal = 20.dp)) {
                // Plant header
                PlantHeader(agrosmart = viewModel.agrosmart)
                Spacer(Modifier.height(16.dp))

                val latest = viewModel.latestMetric
                if (latest != null) {
                    LatestMetricsCard(metric = latest)
                    Spacer(Modifier.height(16.dp))
                }

                if (metrics.isNotEmpty()) {
                    MetricChartCard(title = "Mean Temperature (last week)", unit = "°C", color = Color(0xFFE57373), metrics = metrics, selector = { it.temperature })
                    Spacer(Modifier.height(16.dp))
                    MetricChartCard(title = "Mean Humidity (last week)", unit = "%", color = Color(0xFF64B5F6), metrics = metrics, selector = { it.humidity })
                    Spacer(Modifier.height(16.dp))
                }

                AgromateButton(text = "Hydrate Now", icon = "water", color = Color(0xFF2196F3), onClick = { viewModel.showControlDialog(true) })
                Spacer(Modifier.height(16.dp))
                AgromateButton(text = "Humidify Now", icon = "water_drop", color = Color(0xFF2196F3), onClick = { viewModel.showControlDialog(false) })
                Spacer(Modifier.height(16.dp))
                AgromateButton(text = "Modify", icon = "edit", color = Color(0xFF2ECC71), onClick = {
                    NavigationState.selectedPlant = viewModel.agrosmart.plant
                    NavigationState.selectedAgrosmart = viewModel.agrosmart
                    NavigationState.pairingMacAddress = viewModel.agrosmart.macAddress
                    NavigationState.pairingEspPassword = ""
                    navController.navigate("plantCareSettings")
                })
                Spacer(Modifier.height(16.dp))
                AgromateButton(text = "Delete", icon = "delete", color = Color.Red, onClick = { viewModel.showDeleteConfirmation() })
                Spacer(Modifier.height(16.dp))
            }
        }
    }
}

@Composable
private fun PlantHeader(agrosmart: OwnedAgrosmart) {
    Surface(shape = MaterialTheme.shapes.large, shadowElevation = 4.dp) {
        Row(modifier = Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
            AsyncImage(
                model = "${Config.API_URL}/plants/${agrosmart.plant.image}",
                contentDescription = agrosmart.plant.name,
                contentScale = ContentScale.Crop,
                modifier = Modifier.size(64.dp)
            )
            Spacer(Modifier.width(12.dp))
            Column {
                Text(agrosmart.plant.name, style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F)))
                Text("Sensor: ${agrosmart.macAddress}", style = MaterialTheme.typography.bodyMedium, color = Color.Gray)
            }
        }
    }
}

@Composable
private fun LatestMetricsCard(metric: AgrosmartMetric) {
    Surface(shape = MaterialTheme.shapes.large, shadowElevation = 4.dp) {
        Column(modifier = Modifier.fillMaxWidth().padding(16.dp)) {
            Text("Latest detection", style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F)))
            Spacer(Modifier.height(12.dp))
            Row {
                MetricTile(label = "Mean Temperature", value = "${metric.temperature.format(1)} °C", modifier = Modifier.weight(1f))
                Spacer(Modifier.width(12.dp))
                MetricTile(label = "Mean Humidity", value = "${metric.humidity.format(1)} %", modifier = Modifier.weight(1f))
            }
            Spacer(Modifier.height(10.dp))
            Text("Updated: ${formatTimestamp(metric.time).split(" ").first()}", color = Color.Gray, style = MaterialTheme.typography.bodySmall)
        }
    }
}

@Composable
private fun MetricTile(label: String, value: String, modifier: Modifier = Modifier) {
    Surface(modifier = modifier, shape = MaterialTheme.shapes.medium, color = Color(0xFFF3F7FA)) {
        Column(modifier = Modifier.padding(12.dp)) {
            Text(label, style = MaterialTheme.typography.bodySmall, color = Color.Gray)
            Spacer(Modifier.height(4.dp))
            Text(value, style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold))
        }
    }
}

@Composable
private fun MetricChartCard(title: String, unit: String, color: Color, metrics: List<AgrosmartMetric>, selector: (AgrosmartMetric) -> Double) {
    val ordered = metrics.reversed()
    val values = ordered.map { selector(it).toFloat() }
    val labels = ordered.mapIndexed { i, m -> i to formatTimestamp(m.time).split(" ").first() }.toMap()

    Surface(shape = MaterialTheme.shapes.large, shadowElevation = 4.dp) {
        Column(modifier = Modifier.fillMaxWidth().padding(16.dp)) {
            Text(title, style = MaterialTheme.typography.titleMedium.copy(fontWeight = FontWeight.Bold, color = Color(0xFF1E3A5F)))
            Spacer(Modifier.height(8.dp))
            Box(modifier = Modifier.fillMaxWidth().height(140.dp)) {
                LineChart(values = values, color = color, labels = labels)
            }
        }
    }
}

@Composable
private fun ControlActionDialog(isHydrate: Boolean, onConfirm: (Int) -> Unit, onDismiss: () -> Unit) {
    var duration by remember { mutableStateOf("1") }
    val action = if (isHydrate) "Hydration" else "Humidification"
    val verb = if (isHydrate) "hydrate" else "humidify"

    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Start $action") },
        text = {
            Column {
                Text("How many minutes do you want to $verb?")
                Spacer(Modifier.height(8.dp))
                OutlinedTextField(
                    value = duration,
                    onValueChange = { duration = it.filter { c -> c.isDigit() } },
                    label = { Text("Minutes") },
                    modifier = Modifier.fillMaxWidth(),
                    singleLine = true,
                )
            }
        },
        confirmButton = {
            TextButton(onClick = { onConfirm(duration.toIntOrNull() ?: 1) }) { Text("Start") }
        },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } }
    )
}

private fun Double.format(digits: Int) = "%.${digits}f".format(this)
