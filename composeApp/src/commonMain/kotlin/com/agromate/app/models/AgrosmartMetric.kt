package com.agromate.app.models

data class AgrosmartMetric(
    val temperature: Double,
    val humidity: Double,
    val time: String,
) {
    companion object {
        fun fromJson(json: Map<String, Any?>): AgrosmartMetric = AgrosmartMetric(
            temperature = (json["temperature"] as? Number)?.toDouble() ?: 0.0,
            humidity = (json["humidity"] as? Number)?.toDouble() ?: 0.0,
            time = json["_time"]?.toString() ?: "",
        )
    }
}
