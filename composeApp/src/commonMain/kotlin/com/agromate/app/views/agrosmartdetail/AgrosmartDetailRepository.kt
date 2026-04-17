package com.agromate.app.views.agrosmartdetail

import com.agromate.app.models.AgrosmartMetric
import com.agromate.app.utils.Config
import com.agromate.app.utils.HttpClientFactory
import com.agromate.app.utils.TokenStorage
import io.ktor.client.call.body
import io.ktor.client.request.delete
import io.ktor.client.request.get
import io.ktor.client.request.header
import io.ktor.client.request.parameter
import io.ktor.client.request.post
import io.ktor.client.request.setBody
import io.ktor.http.ContentType
import io.ktor.http.HttpHeaders
import io.ktor.http.contentType
import kotlinx.serialization.json.*

class AgrosmartDetailRepository {
    private val client = HttpClientFactory.createHttpClient()

    suspend fun getMetricsHistory(macAddress: String): List<AgrosmartMetric> {
        val token = TokenStorage.getToken() ?: return emptyList()
        return try {
            val response = client.get("${Config.API_URL}/agrosmart_mean_metrics") {
                header(HttpHeaders.Authorization, "Bearer $token")
                parameter("id", macAddress)
                parameter("interval", "24")
                parameter("time_window", "7")
            }
            val body = response.body<JsonObject>()
            val data = body["data"] as? JsonArray ?: return emptyList()
            data.mapNotNull { element ->
                try { AgrosmartMetric.fromJson(element.jsonObject.toFlatMap()) } catch (e: Exception) { null }
            }
        } catch (e: Exception) {
            println("Error fetching metrics history: ${e.message}")
            emptyList()
        }
    }

    suspend fun deleteAgrosmart(macAddress: String): Boolean {
        val token = TokenStorage.getToken() ?: return false
        return try {
            val response = client.delete("${Config.API_URL}/agrosmart") {
                header(HttpHeaders.Authorization, "Bearer $token")
                parameter("id", macAddress)
            }
            response.status.value in 200..299
        } catch (e: Exception) {
            println("Error deleting agrosmart: ${e.message}")
            false
        }
    }

    suspend fun controlAgrosmart(macAddress: String, hydrateDuration: Int, humidifyDuration: Int): Boolean {
        val token = TokenStorage.getToken() ?: return false
        return try {
            val response = client.post("${Config.API_URL}/agrosmart_control") {
                header(HttpHeaders.Authorization, "Bearer $token")
                contentType(ContentType.Application.Json)
                setBody(buildJsonObject {
                    put("macAddress", macAddress)
                    put("hydrate", hydrateDuration)
                    put("humidify", humidifyDuration)
                })
            }
            response.status.value in 200..299
        } catch (e: Exception) {
            println("Error controlling agrosmart: ${e.message}")
            false
        }
    }
}

private fun JsonObject.toFlatMap(): Map<String, Any?> =
    entries.associate { (k, v) -> k to when (v) {
        is JsonNull -> null
        is JsonPrimitive -> if (v.isString) v.content else v.content.toLongOrNull() ?: v.content.toDoubleOrNull() ?: v.content
        else -> v.toString()
    }}
