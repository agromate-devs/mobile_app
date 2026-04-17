package com.agromate.app.platform

import com.agromate.app.models.Plant

interface PairingCallbacks {
    fun onConnected(macAddress: String)
    fun onFailed()
}

expect class PairingHelper {
    fun startProvisioning(
        ssid: String,
        wifiPassword: String,
        mqttUrl: String,
        espPassword: String,
        callbacks: PairingCallbacks,
    )
    fun stop()
}

expect suspend fun getWifiSsid(): String?

expect suspend fun requestLocationPermission(): Boolean
