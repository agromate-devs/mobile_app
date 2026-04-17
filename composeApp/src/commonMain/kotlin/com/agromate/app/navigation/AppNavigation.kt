package com.agromate.app.navigation

import androidx.compose.runtime.Composable
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.rememberNavController
import com.agromate.app.utils.TokenStorage
import com.agromate.app.views.login.LoginScreen
import com.agromate.app.views.register.RegisterScreen
import com.agromate.app.views.mainui.MainScreen
import com.agromate.app.views.agrosmartdetail.AgrosmartDetailScreen
import com.agromate.app.views.plantdetail.PlantDetailScreen
import com.agromate.app.views.pairing.PairingScreen
import com.agromate.app.views.plantcaresettings.PlantCareSettingsScreen

@Composable
fun AppNavigation() {
    val navController = rememberNavController()
    val startDestination = if (TokenStorage.getToken() != null) MainRoute else LoginRoute

    NavHost(navController = navController, startDestination = startDestination) {
        composable<LoginRoute> {
            LoginScreen(navController = navController)
        }
        composable<RegisterRoute> {
            RegisterScreen(navController = navController)
        }
        composable<MainRoute> {
            MainScreen(navController = navController)
        }
        composable("plantDetail") {
            PlantDetailScreen(navController = navController)
        }
        composable("pairing") {
            PairingScreen(navController = navController)
        }
        composable("plantCareSettings") {
            PlantCareSettingsScreen(navController = navController)
        }
        composable("agrosmartDetail") {
            AgrosmartDetailScreen(navController = navController)
        }
    }
}
