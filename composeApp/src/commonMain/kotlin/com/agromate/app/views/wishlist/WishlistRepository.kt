package com.agromate.app.views.wishlist

import com.agromate.app.models.Plant
import com.agromate.app.utils.Config
import com.agromate.app.utils.HttpClientFactory
import com.agromate.app.utils.TokenStorage
import io.ktor.client.call.body
import io.ktor.client.request.delete
import io.ktor.client.request.get
import io.ktor.client.request.header
import io.ktor.client.request.parameter
import io.ktor.http.HttpHeaders
import kotlinx.serialization.json.*
import com.agromate.app.views.search.toAny
import com.agromate.app.views.search.toAnyMap

class WishlistRepository {
    private val client = HttpClientFactory.createHttpClient()

    suspend fun getWishlist(): List<Plant> {
        val token = TokenStorage.getToken() ?: return emptyList()
        return try {
            val response = client.get("${Config.API_URL}/wishlist") {
                header(HttpHeaders.Authorization, "Bearer $token")
            }
            val body = response.body<JsonObject>()
            val messageStr = body["message"]?.jsonPrimitive?.content ?: return emptyList()
            val parsed = Json.parseToJsonElement(messageStr) as? JsonArray ?: return emptyList()
            parsed.mapNotNull { element ->
                try {
                    val obj = element.jsonObject
                    val plantObj = obj["plant"]?.jsonObject ?: return@mapNotNull null
                    Plant.fromJson(plantObj.toAnyMap())
                } catch (e: Exception) { null }
            }
        } catch (e: Exception) {
            println("Error fetching wishlist: ${e.message}")
            emptyList()
        }
    }

    suspend fun removePlant(plantId: Int): Boolean {
        val token = TokenStorage.getToken() ?: return false
        return try {
            val response = client.delete("${Config.API_URL}/wishlist") {
                header(HttpHeaders.Authorization, "Bearer $token")
                parameter("plantId", plantId)
            }
            response.status.value in 200..299
        } catch (e: Exception) {
            println("Error removing plant: ${e.message}")
            false
        }
    }
}
