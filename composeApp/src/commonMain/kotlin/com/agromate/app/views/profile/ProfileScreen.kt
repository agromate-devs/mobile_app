package com.agromate.app.views.profile

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ExitToApp
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavController
import com.agromate.app.navigation.LoginRoute
import com.agromate.app.widgets.AgromateAppBar

@Composable
fun ProfileScreen(navController: NavController, viewModel: ProfileViewModel = viewModel { ProfileViewModel() }) {
    val logoutSuccess by viewModel.logoutSuccess.collectAsStateWithLifecycle()

    LaunchedEffect(logoutSuccess) {
        if (logoutSuccess) {
            navController.navigate(LoginRoute) { popUpTo(0) { inclusive = true } }
        }
    }

    Column(modifier = Modifier.fillMaxSize()) {
        AgromateAppBar(
            title = "Welcome to your profile!",
            subTitle = "This is your personal dashboard",
            showAvatar = true,
        )
        Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
            Button(
                onClick = { viewModel.logout() },
                colors = ButtonDefaults.buttonColors(containerColor = Color.Red),
            ) {
                Icon(Icons.Default.ExitToApp, contentDescription = "Logout")
                Spacer(Modifier.width(8.dp))
                Text("Logout")
            }
        }
    }
}
