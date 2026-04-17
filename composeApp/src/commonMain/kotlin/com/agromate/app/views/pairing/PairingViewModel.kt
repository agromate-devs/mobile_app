package com.agromate.app.views.pairing

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.agromate.app.models.Plant
import com.agromate.app.platform.PairingCallbacks
import com.agromate.app.platform.PairingHelper
import com.agromate.app.platform.getWifiSsid
import com.agromate.app.platform.requestLocationPermission
import com.agromate.app.utils.Config
import com.agromate.app.utils.generateRandomPassword
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

sealed class PairingUiState {
    object Idle : PairingUiState()
    object RequestingPermission : PairingUiState()
    data class WifiConfirmation(val ssid: String) : PairingUiState()
    object Pairing : PairingUiState()
    data class Success(val macAddress: String, val espPassword: String) : PairingUiState()
    object Failure : PairingUiState()
    object WebNotSupported : PairingUiState()
}

class PairingViewModel(val plant: Plant) : ViewModel() {
    private val _state = MutableStateFlow<PairingUiState>(PairingUiState.Idle)
    val state: StateFlow<PairingUiState> = _state

    private val _wifiPassword = MutableStateFlow("")
    val wifiPassword: StateFlow<String> = _wifiPassword

    private val pairingHelper = PairingHelper()

    fun setWifiPassword(value: String) { _wifiPassword.value = value }

    fun startPairing() {
        viewModelScope.launch {
            _state.value = PairingUiState.RequestingPermission
            val granted = requestLocationPermission()
            if (!granted) {
                _state.value = PairingUiState.Failure
                return@launch
            }
            val ssid = getWifiSsid()
            if (ssid != null) {
                _state.value = PairingUiState.WifiConfirmation(ssid)
            } else {
                _state.value = PairingUiState.Failure
            }
        }
    }

    fun confirmPairing(ssid: String) {
        if (_wifiPassword.value.length < 8) {
            _state.value = PairingUiState.Failure
            return
        }
        _state.value = PairingUiState.Pairing
        val espPassword = generateRandomPassword(16)
        pairingHelper.startProvisioning(
            ssid = ssid,
            wifiPassword = _wifiPassword.value,
            mqttUrl = Config.MQTT_URL,
            espPassword = espPassword,
            callbacks = object : PairingCallbacks {
                override fun onConnected(macAddress: String) {
                    _state.value = PairingUiState.Success(macAddress, espPassword)
                    pairingHelper.stop()
                }
                override fun onFailed() {
                    _state.value = PairingUiState.Failure
                }
            }
        )
    }

    fun dismissFailure() { _state.value = PairingUiState.Idle }
}
