package com.agromate.app.models

data class OwnedAgrosmart(
    val macAddress: String,
    val plant: Plant,
) {
    companion object {
        fun fromJson(json: Map<String, Any?>): OwnedAgrosmart {
            @Suppress("UNCHECKED_CAST")
            val plantJson = (json["plant"] as? Map<String, Any?>) ?: emptyMap()
            @Suppress("UNCHECKED_CAST")
            val configJson = (json["plantConfig"] as? Map<String, Any?>) ?: emptyMap()
            val merged = plantJson + configJson
            return OwnedAgrosmart(
                macAddress = json["macAddress"]?.toString() ?: "",
                plant = Plant.fromJson(merged),
            )
        }
    }
}
