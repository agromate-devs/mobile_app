package com.agromate.app.views.search

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavController
import com.agromate.app.navigation.NavigationState
import com.agromate.app.widgets.AgromateAppBar
import com.agromate.app.widgets.PlantSearchCard

@Composable
fun SearchScreen(navController: NavController, viewModel: SearchViewModel = viewModel { SearchViewModel() }) {
    val plants by viewModel.plants.collectAsStateWithLifecycle()
    val isLoading by viewModel.isLoading.collectAsStateWithLifecycle()

    Column(modifier = Modifier.fillMaxSize()) {
        AgromateAppBar(
            title = "Search new plants to plant!",
            subTitle = "The adventure begins here.",
            showSearchBar = true,
        )
        if (isLoading) {
            Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                CircularProgressIndicator()
            }
        } else {
            LazyColumn(modifier = Modifier.weight(1f)) {
                items(plants) { plant ->
                    PlantSearchCard(
                        plant = plant,
                        onClick = {
                            NavigationState.selectedPlant = plant
                            navController.navigate("plantDetail")
                        }
                    )
                }
            }
        }
    }
}
