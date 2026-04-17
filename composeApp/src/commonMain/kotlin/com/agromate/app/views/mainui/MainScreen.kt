package com.agromate.app.views.mainui

import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.navigation.NavController
import com.agromate.app.navigation.LoginRoute
import com.agromate.app.utils.TokenStorage
import com.agromate.app.views.home.HomeScreen
import com.agromate.app.views.profile.ProfileScreen
import com.agromate.app.views.search.SearchScreen
import com.agromate.app.views.wishlist.WishlistScreen

@Composable
fun MainScreen(navController: NavController) {
    val token = TokenStorage.getToken()
    if (token == null) {
        LaunchedEffect(Unit) {
            navController.navigate(LoginRoute) {
                popUpTo(0) { inclusive = true }
            }
        }
        return
    }

    var selectedTab by remember { mutableIntStateOf(0) }

    Scaffold(
        bottomBar = {
            NavigationBar {
                NavigationBarItem(
                    selected = selectedTab == 0,
                    onClick = { selectedTab = 0 },
                    icon = { Icon(Icons.Default.Home, contentDescription = "Home") },
                    label = { Text("Home") },
                )
                NavigationBarItem(
                    selected = selectedTab == 1,
                    onClick = { selectedTab = 1 },
                    icon = { Icon(Icons.Default.Search, contentDescription = "Search") },
                    label = { Text("Search") },
                )
                NavigationBarItem(
                    selected = selectedTab == 2,
                    onClick = { selectedTab = 2 },
                    icon = { Icon(Icons.Default.Favorite, contentDescription = "Favorite") },
                    label = { Text("Favorite") },
                )
                NavigationBarItem(
                    selected = selectedTab == 3,
                    onClick = { selectedTab = 3 },
                    icon = { Icon(Icons.Default.Person, contentDescription = "Profile") },
                    label = { Text("Profile") },
                )
            }
        }
    ) { innerPadding ->
        when (selectedTab) {
            0 -> HomeScreen(navController = navController)
            1 -> SearchScreen(navController = navController)
            2 -> WishlistScreen(navController = navController)
            3 -> ProfileScreen(navController = navController)
            else -> HomeScreen(navController = navController)
        }
    }
}
