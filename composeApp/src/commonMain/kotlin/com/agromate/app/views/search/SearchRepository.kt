package com.agromate.app.views.search

import com.agromate.app.models.Plant
import com.agromate.app.utils.Config
import com.agromate.app.utils.HttpClientFactory
import com.agromate.app.utils.TokenStorage
import io.ktor.client.call.body
import io.ktor.client.request.get
import io.ktor.client.request.header
import io.ktor.http.HttpHeaders
import kotlinx.serialization.json.*

class SearchRepository {
    private val client = HttpClientFactory.createHttpClient()

    suspend fun getPlants(): List<Plant> {
        val token = TokenStorage.getToken() ?: return emptyList()
        return try {
            val response = client.get("${Config.API_URL}/plants") {
                header(HttpHeaders.Authorization, "Bearer $token")
            }
            val body = response.body<JsonObject>()
            val data = body["data"] as? JsonArray ?: return emptyList()
            data.mapNotNull { element ->
                try { Plant.fromJson(element.jsonObject.toAnyMap()) } catch (e: Exception) { null }
            }
        } catch (e: Exception) {
            println("Error fetching plants: ${e.message}")
            emptyList()
        }
    }
}

internal fun JsonObject.toAnyMap(): Map<String, Any?> =
    entries.associate { (k, v) -> k to v.toAny() }

internal fun JsonElement.toAny(): Any? = when (this) {
    is JsonNull -> null
    is JsonPrimitive -> when {
        isString -> content
        content == "true" -> true
        content == "false" -> false
        else -> content.toLongOrNull() ?: content.toDoubleOrNull() ?: content
    }
    is JsonObject -> toAnyMap()
    is JsonArray -> map { it.toAny() }
}
