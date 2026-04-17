package com.agromate.app.views.home

import com.agromate.app.models.OwnedAgrosmart
import com.agromate.app.utils.Config
import com.agromate.app.utils.HttpClientFactory
import com.agromate.app.utils.TokenStorage
import io.ktor.client.call.body
import io.ktor.client.request.get
import io.ktor.client.request.header
import io.ktor.client.request.parameter
import io.ktor.http.HttpHeaders
import kotlinx.serialization.json.*

class HomeRepository {
    private val client = HttpClientFactory.createHttpClient()

    suspend fun getAgrosmarts(): List<OwnedAgrosmart> {
        val token = TokenStorage.getToken() ?: return emptyList()
        return try {
            val response = client.get("${Config.API_URL}/agrosmart") {
                header(HttpHeaders.Authorization, "Bearer $token")
            }
            val body = response.body<JsonObject>()
            val data = body["data"] as? JsonArray ?: return emptyList()
            data.mapNotNull { element ->
                try {
                    OwnedAgrosmart.fromJson(element.jsonObject.toMap())
                } catch (e: Exception) {
                    println("Error parsing agrosmart: ${e.message}")
                    null
                }
            }
        } catch (e: Exception) {
            println("Error fetching agrosmarts: ${e.message}")
            emptyList()
        }
    }

    suspend fun getMetricsForAgrosmart(macAddress: String): Map<String, Any?>? {
        val token = TokenStorage.getToken() ?: return null
        return try {
            val response = client.get("${Config.API_URL}/agrosmart_metrics") {
                header(HttpHeaders.Authorization, "Bearer $token")
                parameter("id", macAddress)
                parameter("limit", "1")
            }
            val body = response.body<JsonObject>()
            val data = body["data"] as? JsonArray ?: return null
            if (data.isEmpty()) return null
            data[0].jsonObject.toMap()
        } catch (e: Exception) {
            println("Error fetching metrics: ${e.message}")
            null
        }
    }
}

private fun JsonObject.toMap(): Map<String, Any?> =
    entries.associate { (key, value) -> key to value.toAny() }

private fun JsonElement.toAny(): Any? = when (this) {
    is JsonNull -> null
    is JsonPrimitive -> when {
        isString -> content
        content == "true" -> true
        content == "false" -> false
        else -> content.toLongOrNull() ?: content.toDoubleOrNull() ?: content
    }
    is JsonObject -> toMap()
    is JsonArray -> map { it.toAny() }
}
