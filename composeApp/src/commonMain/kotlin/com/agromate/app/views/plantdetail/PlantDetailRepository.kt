package com.agromate.app.views.plantdetail

import com.agromate.app.utils.Config
import com.agromate.app.utils.HttpClientFactory
import com.agromate.app.utils.TokenStorage
import io.ktor.client.request.header
import io.ktor.client.request.post
import io.ktor.client.request.setBody
import io.ktor.client.statement.HttpResponse
import io.ktor.http.ContentType
import io.ktor.http.HttpHeaders
import io.ktor.http.contentType
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.put

class PlantDetailRepository {
    private val client = HttpClientFactory.createHttpClient()

    suspend fun addToWishlist(plantId: Int): Int? {
        val token = TokenStorage.getToken() ?: throw Exception("Not authenticated")
        return try {
            val response: HttpResponse = client.post("${Config.API_URL}/wishlist") {
                header(HttpHeaders.Authorization, "Bearer $token")
                contentType(ContentType.Application.Json)
                setBody(buildJsonObject { put("plantId", plantId) })
            }
            response.status.value
        } catch (e: Exception) {
            println("Error adding to wishlist: ${e.message}")
            null
        }
    }
}
