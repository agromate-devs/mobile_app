package com.agromate.app.views.plantcaresettings

import com.agromate.app.models.PlantDetails
import com.agromate.app.utils.Config
import com.agromate.app.utils.HttpClientFactory
import com.agromate.app.utils.TokenStorage
import io.ktor.client.call.body
import io.ktor.client.request.header
import io.ktor.client.request.patch
import io.ktor.client.request.post
import io.ktor.client.request.setBody
import io.ktor.http.ContentType
import io.ktor.http.HttpHeaders
import io.ktor.http.contentType
import kotlinx.serialization.json.*

class PlantCareSettingsRepository {
    private val client = HttpClientFactory.createHttpClient()

    suspend fun registerAgrosmart(
        macAddress: String,
        espPassword: String,
        plantId: String,
        details: PlantDetails,
    ): Boolean {
        val token = TokenStorage.getToken() ?: return false
        return try {
            val body = buildJsonObject {
                put("macAddress", macAddress)
                put("espPassword", espPassword)
                put("plantID", plantId)
                details.toJsonMap().forEach { (k, v) ->
                    when (v) {
                        is Int -> put(k, v)
                        is Double -> put(k, v)
                        is Boolean -> put(k, v)
                        is String -> put(k, v)
                        null -> put(k, JsonNull)
                        else -> put(k, v.toString())
                    }
                }
            }
            val response = client.post("${Config.API_URL}/agrosmart") {
                header(HttpHeaders.Authorization, "Bearer $token")
                contentType(ContentType.Application.Json)
                setBody(body)
            }
            response.status.value in 200..299
        } catch (e: Exception) {
            println("Error registering agrosmart: ${e.message}")
            false
        }
    }

    suspend fun updateAgrosmart(macAddress: String, details: PlantDetails): Boolean {
        val token = TokenStorage.getToken() ?: return false
        return try {
            val body = buildJsonObject {
                put("macAddress", macAddress)
                details.toJsonMap().forEach { (k, v) ->
                    when (v) {
                        is Int -> put(k, v)
                        is Double -> put(k, v)
                        is Boolean -> put(k, v)
                        is String -> put(k, v)
                        null -> put(k, JsonNull)
                        else -> put(k, v.toString())
                    }
                }
            }
            val response = client.patch("${Config.API_URL}/agrosmart") {
                header(HttpHeaders.Authorization, "Bearer $token")
                contentType(ContentType.Application.Json)
                setBody(body)
            }
            response.status.value in 200..299
        } catch (e: Exception) {
            println("Error updating agrosmart: ${e.message}")
            false
        }
    }
}
