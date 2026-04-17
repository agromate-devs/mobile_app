package com.agromate.app.models

import kotlinx.serialization.Serializable

@Serializable
data class PlantDetails(
    val soilMoisture: Int = 55,
    val targetHumidity: Int = 70,
    val lightIntensity: Int = 8,
    val temperatureMin: Double = 18.0,
    val temperatureMax: Double = 26.0,
    val lightDuration: Int = 8,
    val lightColor: Int = 0xFFFFFFFF.toInt(), // White by default (ARGB)
    val isTimeBasedIrrigationEnabled: Boolean = false,
    val wateringFrequency: Int? = null,
    val wateringDuration: Int? = null,
    val enableDaytimeIrrigation: Boolean = true,
) {
    fun toJsonMap(): Map<String, Any?> = mapOf(
        "soilMoisture" to soilMoisture,
        "targetHumidity" to targetHumidity,
        "lightIntensity" to lightIntensity,
        "temperatureMin" to temperatureMin,
        "temperatureMax" to temperatureMax,
        "lightDuration" to lightDuration,
        "lightColor" to lightColor,
        "isTimeBasedIrrigationEnabled" to isTimeBasedIrrigationEnabled,
        "wateringFrequency" to wateringFrequency,
        "wateringDuration" to wateringDuration,
        "enableDaytimeIrrigation" to enableDaytimeIrrigation,
    )

    companion object {
        fun fromJson(json: Map<String, Any?>): PlantDetails {
            fun int(key: String, default: Int = 0): Int =
                (json[key] as? Number)?.toInt() ?: default
            fun double(key: String, default: Double = 0.0): Double =
                (json[key] as? Number)?.toDouble() ?: default
            fun bool(key: String, default: Boolean = false): Boolean =
                json[key] as? Boolean ?: default
            fun intOrNull(key: String): Int? = (json[key] as? Number)?.toInt()

            return PlantDetails(
                soilMoisture = int("soilMoisture", 55),
                targetHumidity = int("targetHumidity", 70),
                lightIntensity = int("lightIntensity", 8),
                temperatureMin = double("temperatureMin", 18.0),
                temperatureMax = double("temperatureMax", 26.0),
                lightDuration = int("lightDuration", 8),
                lightColor = json["lightColor"]?.toString()?.toIntOrNull() ?: 0xFFFFFFFF.toInt(),
                isTimeBasedIrrigationEnabled = bool("isTimeBasedIrrigationEnabled"),
                wateringFrequency = intOrNull("wateringFrequency"),
                wateringDuration = intOrNull("wateringDuration"),
                enableDaytimeIrrigation = bool("enableDaytimeIrrigation", true),
            )
        }
    }
}
