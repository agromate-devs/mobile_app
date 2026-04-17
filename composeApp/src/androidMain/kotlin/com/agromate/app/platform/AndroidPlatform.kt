package com.agromate.app.platform

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.net.wifi.WifiManager
import androidx.core.content.ContextCompat
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

// Application context must be provided before pairing is used
lateinit var appContext: Context

actual class PairingHelper {
    actual fun startProvisioning(
        ssid: String,
        wifiPassword: String,
        mqttUrl: String,
        espPassword: String,
        callbacks: PairingCallbacks,
    ) {
        // ESP SmartConfig provisioning — requires EspTouch SDK dependency.
        // When that dependency is added, replace this with:
        //
        //   val task = EsptouchTask(ssid, null, wifiPassword, appContext)
        //   val results = task.executeForResults(1)
        //   if (results.isNotEmpty() && results[0].isSuc) {
        //       val mac = results[0].bssid.replace(":", "").uppercase()
        //       callbacks.onConnected(mac)
        //   } else {
        //       callbacks.onFailed()
        //   }
        //
        // For now, simulate failure after a short delay.
        callbacks.onFailed()
    }

    actual fun stop() {
        // Stop the provisioning task
    }
}

actual suspend fun getWifiSsid(): String? = withContext(Dispatchers.IO) {
    try {
        val wifiManager = appContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
        val wifiInfo = wifiManager.connectionInfo
        wifiInfo.ssid?.removePrefix("\"")?.removeSuffix("\"")
    } catch (e: Exception) {
        null
    }
}

actual suspend fun requestLocationPermission(): Boolean {
    return ContextCompat.checkSelfPermission(
        appContext,
        Manifest.permission.ACCESS_FINE_LOCATION
    ) == PackageManager.PERMISSION_GRANTED
}
