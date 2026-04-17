package com.agromate.app.platform

actual class PairingHelper {
    actual fun startProvisioning(
        ssid: String,
        wifiPassword: String,
        mqttUrl: String,
        espPassword: String,
        callbacks: PairingCallbacks,
    ) {
        // Web does not support ESP SmartConfig pairing
        callbacks.onFailed()
    }

    actual fun stop() {}
}

actual suspend fun getWifiSsid(): String? = null

actual suspend fun requestLocationPermission(): Boolean = false
