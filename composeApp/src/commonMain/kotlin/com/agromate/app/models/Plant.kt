package com.agromate.app.models

import androidx.compose.ui.graphics.Color
import kotlinx.serialization.Serializable

data class ColorName(val name: String, val color: Color)

@Serializable
data class Plant(
    val id: Int = 0,
    val image: String = "",
    val imageCopyright: String = "",
    val description: String = "",
    val name: String = "",
    val plantColorArgb: Int = 0xFF2ECC71.toInt(),
    val details: PlantDetails = PlantDetails(),
    val difficultyLevel: Int = 0,
) {
    val plantColor: Color get() = Color(plantColorArgb)

    val temperatureMin: Double get() = details.temperatureMin
    val temperatureMax: Double get() = details.temperatureMax
    val humidity: Int get() = details.targetHumidity

    fun getLightColor(): ColorName {
        return when (details.lightColor) {
            Color.Red.toArgb() -> ColorName("Red", Color.Red)
            Color.Green.toArgb() -> ColorName("Green", Color.Green)
            Color.Blue.toArgb() -> ColorName("Blue", Color.Blue)
            Color.Yellow.toArgb() -> ColorName("Yellow", Color.Yellow)
            0xFFFFA500.toInt() -> ColorName("Orange", Color(0xFFFFA500))
            Color.Magenta.toArgb() -> ColorName("Purple", Color.Magenta)
            Color(0xFFFF69B4).toArgb() -> ColorName("Pink", Color(0xFFFF69B4))
            else -> ColorName("White", Color.White)
        }
    }

    companion object {
        fun fromJson(json: Map<String, Any?>): Plant {
            val plantColorArgb: Int = try {
                (json["plantColor"] as? Number)?.toInt() ?: 0xFF2ECC71.toInt()
            } catch (e: Exception) {
                0xFF2ECC71.toInt()
            }

            return Plant(
                id = (json["id"] as? Number)?.toInt() ?: 0,
                image = json["image"]?.toString() ?: "",
                imageCopyright = json["imageCopyright"]?.toString() ?: "",
                description = json["description"]?.toString() ?: "",
                name = json["name"]?.toString() ?: "",
                plantColorArgb = plantColorArgb,
                details = PlantDetails.fromJson(json),
                difficultyLevel = (json["difficultyLevel"] as? Number)?.toInt() ?: 0,
            )
        }
    }
}

fun Color.toArgb(): Int {
    val a = (alpha * 255).toInt()
    val r = (red * 255).toInt()
    val g = (green * 255).toInt()
    val b = (blue * 255).toInt()
    return (a shl 24) or (r shl 16) or (g shl 8) or b
}
