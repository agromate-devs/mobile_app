package com.agromate.app.views.home

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavController
import com.agromate.app.models.OwnedAgrosmart
import com.agromate.app.navigation.NavigationState
import com.agromate.app.widgets.AgromateAppBar
import com.agromate.app.widgets.AgrosmartMetricsCard

@Composable
fun HomeScreen(navController: NavController, viewModel: HomeViewModel = viewModel { HomeViewModel() }) {
    val agrosmarts by viewModel.agrosmarts.collectAsStateWithLifecycle()
    val isLoading by viewModel.isLoading.collectAsStateWithLifecycle()

    Column(modifier = Modifier.fillMaxSize()) {
        AgromateAppBar(
            title = "Hello ${viewModel.username}",
            subTitle = "Welcome to Agromate!",
            showAvatar = true,
        )
        Padding(padding = PaddingValues(start = 20.dp, top = 20.dp)) {
            Text(
                text = "My Plants",
                style = MaterialTheme.typography.titleLarge,
            )
        }
        if (isLoading) {
            Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                CircularProgressIndicator()
            }
        } else if (agrosmarts.isEmpty()) {
            Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text("You don't have any plants yet.", style = MaterialTheme.typography.bodyLarge)
                    Text("Please search for plants to add to your collection.", style = MaterialTheme.typography.bodyMedium)
                }
            }
        } else {
            LazyColumn(modifier = Modifier.fillMaxSize()) {
                items(agrosmarts) { agrosmart ->
                    AgrosmartMetricsCardWithData(agrosmart = agrosmart, viewModel = viewModel, navController = navController)
                }
            }
        }
    }
}

@Composable
private fun AgrosmartMetricsCardWithData(
    agrosmart: OwnedAgrosmart,
    viewModel: HomeViewModel,
    navController: NavController,
) {
    var metrics by remember { mutableStateOf<Map<String, Any?>?>(null) }
    var loading by remember { mutableStateOf(true) }

    LaunchedEffect(agrosmart.macAddress) {
        metrics = viewModel.getMetrics(agrosmart.macAddress)
        loading = false
    }

    if (loading) {
        Box(Modifier.fillMaxWidth().height(100.dp), contentAlignment = Alignment.Center) {
            CircularProgressIndicator()
        }
    } else {
        AgrosmartMetricsCard(
            metrics = metrics,
            plant = agrosmart.plant,
            id = agrosmart.macAddress,
            modifier = Modifier.clickable {
                NavigationState.selectedAgrosmart = agrosmart
                navController.navigate("agrosmartDetail")
            }
        )
    }
}

@Composable
private fun Padding(padding: PaddingValues, content: @Composable () -> Unit) {
    Box(modifier = Modifier.padding(padding)) { content() }
}
