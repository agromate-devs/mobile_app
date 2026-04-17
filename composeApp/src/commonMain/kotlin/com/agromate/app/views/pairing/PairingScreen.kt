package com.agromate.app.views.pairing

import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.NavController
import com.agromate.app.models.Plant
import com.agromate.app.navigation.NavigationState

@Composable
fun PairingScreen(
    navController: NavController,
    viewModel: PairingViewModel = viewModel {
        PairingViewModel(NavigationState.selectedPlant ?: Plant())
    }
) {
    val state by viewModel.state.collectAsStateWithLifecycle()

    when (val s = state) {
        is PairingUiState.WifiConfirmation -> {
            WifiPasswordDialog(
                ssid = s.ssid,
                password = viewModel.wifiPassword.collectAsState().value,
                onPasswordChange = viewModel::setWifiPassword,
                onConfirm = { viewModel.confirmPairing(s.ssid) },
                onCancel = { viewModel.dismissFailure() }
            )
        }
        is PairingUiState.Pairing -> {
            AlertDialog(
                onDismissRequest = {},
                title = { Text("Pairing in progress...") },
                text = {
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        CircularProgressIndicator()
                        Spacer(Modifier.height(16.dp))
                        Text("Please wait while we pair your Agrosmart device.", textAlign = TextAlign.Center)
                    }
                },
                confirmButton = {}
            )
        }
        is PairingUiState.Success -> {
            LaunchedEffect(s) {
                NavigationState.selectedPlant = viewModel.plant
                NavigationState.pairingMacAddress = s.macAddress
                NavigationState.pairingEspPassword = s.espPassword
                navController.navigate("plantCareSettings")
            }
        }
        is PairingUiState.Failure -> {
            AlertDialog(
                onDismissRequest = { viewModel.dismissFailure() },
                title = { Text("Pairing Failed") },
                text = { Text("We couldn't pair your Agrosmart device. Please make sure the device is in pairing mode and try again.") },
                confirmButton = { TextButton(onClick = { viewModel.dismissFailure() }) { Text("OK") } }
            )
        }
        else -> {}
    }

    Scaffold(
        topBar = {
            @OptIn(ExperimentalMaterial3Api::class)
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
        Box(
            modifier = Modifier.fillMaxSize().padding(padding),
            contentAlignment = Alignment.Center,
        ) {
            Column(
                modifier = Modifier.padding(horizontal = 24.dp),
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(
                    "Pair a new Agrosmart",
                    textAlign = TextAlign.Center,
                    fontWeight = FontWeight.Bold,
                    color = Color(0xFF1F3A5F),
                    fontSize = 28.sp,
                )
                Spacer(Modifier.height(20.dp))
                Button(
                    onClick = { viewModel.startPairing() },
                    modifier = Modifier.fillMaxWidth().height(48.dp),
                ) { Text("Start the pairing") }
                Spacer(Modifier.height(32.dp))
                Text(
                    "The search requires active geolocation, a 2.4GHz wifi network, and can take a few minutes",
                    textAlign = TextAlign.Center,
                    color = Color(0xFFB0B0B0),
                    fontSize = 14.sp,
                )
            }
        }
    }
}

@Composable
private fun WifiPasswordDialog(
    ssid: String,
    password: String,
    onPasswordChange: (String) -> Unit,
    onConfirm: () -> Unit,
    onCancel: () -> Unit,
) {
    AlertDialog(
        onDismissRequest = onCancel,
        title = { Text("Confirm WiFi") },
        text = {
            Column {
                Text("Please enter the password for the WiFi network: $ssid")
                Spacer(Modifier.height(16.dp))
                OutlinedTextField(
                    value = password,
                    onValueChange = onPasswordChange,
                    label = { Text("Password") },
                    visualTransformation = PasswordVisualTransformation(),
                    modifier = Modifier.fillMaxWidth(),
                    singleLine = true,
                )
            }
        },
        confirmButton = { TextButton(onClick = onConfirm) { Text("Confirm") } },
        dismissButton = { TextButton(onClick = onCancel) { Text("Cancel") } },
    )
}
