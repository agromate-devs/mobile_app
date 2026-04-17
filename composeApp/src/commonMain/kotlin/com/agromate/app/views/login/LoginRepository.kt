package com.agromate.app.views.login

import com.agromate.app.utils.Config
import com.agromate.app.utils.HttpClientFactory
import com.agromate.app.utils.hashPassword
import io.ktor.client.call.body
import io.ktor.client.request.get
import io.ktor.client.request.parameter
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.jsonPrimitive

class LoginRepository {
    private val client = HttpClientFactory.createHttpClient()

    suspend fun login(username: String, password: String): String {
        return try {
            val response = client.get("${Config.API_URL}/login") {
                parameter("username", username)
                parameter("password", hashPassword(password))
            }
            val body = response.body<JsonObject>()
            body["message"]?.jsonPrimitive?.content ?: ""
        } catch (e: Exception) {
            println("Login error: ${e.message}")
            ""
        }
    }
}
