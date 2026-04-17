package com.agromate.app.views.register

import com.agromate.app.utils.Config
import com.agromate.app.utils.HttpClientFactory
import com.agromate.app.utils.hashPassword
import io.ktor.client.call.body
import io.ktor.client.request.post
import io.ktor.client.request.setBody
import io.ktor.http.ContentType
import io.ktor.http.contentType
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlinx.serialization.json.put

class RegisterRepository {
    private val client = HttpClientFactory.createHttpClient()

    suspend fun register(email: String, username: String, password: String): String {
        return try {
            val response = client.post("${Config.API_URL}/register") {
                contentType(ContentType.Application.Json)
                setBody(buildJsonObject {
                    put("email", email)
                    put("username", username)
                    put("password", hashPassword(password))
                })
            }
            val body = response.body<JsonObject>()
            body["message"]?.jsonPrimitive?.content ?: ""
        } catch (e: Exception) {
            println("Register error: ${e.message}")
            ""
        }
    }
}
