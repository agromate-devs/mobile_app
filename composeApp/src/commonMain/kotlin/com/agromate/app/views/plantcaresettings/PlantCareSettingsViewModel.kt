package com.agromate.app.views.plantcaresettings

import androidx.compose.ui.graphics.Color
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.agromate.app.models.Plant
import com.agromate.app.models.PlantDetails
import com.agromate.app.models.toArgb
import com.agromate.app.utils.TokenStorage
import com.agromate.app.utils.getUsername
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

data class PlantCareState(
    val soilMoistureThreshold: Int = 55,
    val targetHumidity: Int = 70,
    val lightIntensity: Int = 8,
    val temperatureMin: Float = 18f,
    val temperatureMax: Float = 26f,
    val lightDuration: Int = 8,
    val lightColor: Color = Color.White,
    val isTimeBasedIrrigationEnabled: Boolean = false,
    val irrigationFrequency: Int = 12,
    val irrigationDuration: Int = 5,
    val enableDaytimeIrrigation: Boolean = true,
)

class PlantCareSettingsViewModel(
    val plant: Plant,
    val macAddress: String,
    val espPassword: String,
) : ViewModel() {
    private val repository = PlantCareSettingsRepository()

    private val _state = MutableStateFlow(PlantCareState())
    val state: StateFlow<PlantCareState> = _state

    private val _username = MutableStateFlow("")
    val username: StateFlow<String> = _username

    private val _message = MutableStateFlow<Pair<String, String>?>(null)
    val message: StateFlow<Pair<String, String>?> = _message

    private val _navigateToMain = MutableStateFlow(false)
    val navigateToMain: StateFlow<Boolean> = _navigateToMain

    init {
        loadUsername()
        loadDefaults()
    }

    private fun loadUsername() {
        val token = TokenStorage.getToken() ?: return
        try { _username.value = getUsername(token) } catch (e: Exception) {}
    }

    private fun loadDefaults() {
        val d = plant.details
        _state.value = PlantCareState(
            soilMoistureThreshold = d.soilMoisture,
            targetHumidity = d.targetHumidity,
            lightIntensity = d.lightIntensity,
            temperatureMin = d.temperatureMin.toFloat(),
            temperatureMax = d.temperatureMax.toFloat(),
            lightDuration = d.lightDuration,
            lightColor = plant.getLightColor().color,
            isTimeBasedIrrigationEnabled = d.isTimeBasedIrrigationEnabled,
            irrigationFrequency = d.wateringFrequency ?: 12,
            irrigationDuration = d.wateringDuration ?: 5,
            enableDaytimeIrrigation = d.enableDaytimeIrrigation,
        )
    }

    fun setSoilMoisture(v: Float) { _state.value = _state.value.copy(soilMoistureThreshold = v.toInt()) }
    fun setTargetHumidity(v: Float) { _state.value = _state.value.copy(targetHumidity = v.toInt()) }
    fun setLightIntensity(v: Float) { _state.value = _state.value.copy(lightIntensity = v.toInt()) }
    fun setTemperatureMin(v: Float) { _state.value = _state.value.copy(temperatureMin = v) }
    fun setTemperatureMax(v: Float) { _state.value = _state.value.copy(temperatureMax = v) }
    fun setLightDuration(v: Float) { _state.value = _state.value.copy(lightDuration = v.toInt()) }
    fun setLightColor(c: Color) { _state.value = _state.value.copy(lightColor = c) }
    fun toggleSoilThreshold(v: Boolean) { _state.value = _state.value.copy(isTimeBasedIrrigationEnabled = !v) }
    fun toggleTimeBased(v: Boolean) { _state.value = _state.value.copy(isTimeBasedIrrigationEnabled = v) }
    fun setIrrigationFrequency(v: Float) { _state.value = _state.value.copy(irrigationFrequency = v.toInt()) }
    fun setIrrigationDuration(v: Float) { _state.value = _state.value.copy(irrigationDuration = v.toInt()) }
    fun toggleDaytimeIrrigation(v: Boolean) { _state.value = _state.value.copy(enableDaytimeIrrigation = v) }
    fun clearMessage() { _message.value = null }
    fun onNavigated() { _navigateToMain.value = false }

    fun applyChanges() {
        val s = _state.value
        if (s.targetHumidity == 0) {
            _message.value = Pair("Invalid Settings", "Target humidity cannot be zero.")
            return
        }
        if (s.temperatureMin >= s.temperatureMax) {
            _message.value = Pair("Invalid Settings", "Minimum temperature must be less than maximum temperature.")
            return
        }
        val details = PlantDetails(
            soilMoisture = s.soilMoistureThreshold,
            targetHumidity = s.targetHumidity,
            lightIntensity = s.lightIntensity,
            temperatureMin = s.temperatureMin.toDouble(),
            temperatureMax = s.temperatureMax.toDouble(),
            lightDuration = s.lightDuration,
            lightColor = s.lightColor.toArgb(),
            isTimeBasedIrrigationEnabled = s.isTimeBasedIrrigationEnabled,
            wateringFrequency = if (s.isTimeBasedIrrigationEnabled) s.irrigationFrequency else null,
            wateringDuration = if (s.isTimeBasedIrrigationEnabled) s.irrigationDuration else null,
            enableDaytimeIrrigation = s.enableDaytimeIrrigation,
        )
        viewModelScope.launch {
            val success = if (espPassword.isEmpty()) {
                repository.updateAgrosmart(macAddress, details)
            } else {
                repository.registerAgrosmart(macAddress, espPassword, plant.id.toString(), details)
            }
            if (success) {
                _message.value = Pair("Settings Applied", "Your plant care settings have been successfully updated.")
                _navigateToMain.value = true
            } else {
                _message.value = Pair("Error", "Failed to apply settings. Please try again.")
            }
        }
    }
}
