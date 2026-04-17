package com.agromate.app.utils

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import org.kotlincrypto.hash.sha2.SHA512
import kotlin.io.encoding.Base64
import kotlin.io.encoding.ExperimentalEncodingApi

fun isValidString(value: String?): String? {
    if (value.isNullOrEmpty()) return "Field cannot be empty"
    return null
}

fun checkValidEmail(email: String?): String? {
    if (email.isNullOrEmpty()) return "Email cannot be empty"
    val emailRegex = Regex("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")
    return if (emailRegex.matches(email)) null else "Please enter a valid email"
}

fun checkValidPassword(password: String?): String? {
    if (password.isNullOrEmpty()) return "Password cannot be empty"
    if (password.length < 8) return "Password must be at least 8 characters long"
    val regex = Regex("^(?=.*[0-9])(?=.*[!@#\$&*~]).+$")
    if (!regex.containsMatchIn(password)) {
        return "Password must contain at least one number and one special character"
    }
    return null
}

@OptIn(ExperimentalEncodingApi::class)
fun hashPassword(password: String): String {
    val digest = SHA512()
    digest.update(password.encodeToByteArray())
    val hash = digest.digest()
    return Base64.encode(hash)
}

@OptIn(ExperimentalEncodingApi::class)
private fun decodeBase64Url(str: String): String {
    var output = str.replace('-', '+').replace('_', '/')
    output = when (output.length % 4) {
        2 -> "$output=="
        3 -> "$output="
        else -> output
    }
    return Base64.decode(output).decodeToString()
}

fun getUsername(token: String): String {
    val parts = token.split(".")
    if (parts.size != 3) return ""
    return try {
        val payload = decodeBase64Url(parts[1])
        val obj = Json.parseToJsonElement(payload).jsonObject
        obj["username"]?.jsonPrimitive?.content ?: ""
    } catch (e: Exception) {
        ""
    }
}

fun formatTimestamp(timestamp: String): String {
    return try {
        val parts = timestamp.split("T")
        if (parts.size >= 2) "${parts[0]} ${parts[1].split(".").first()}"
        else timestamp
    } catch (e: Exception) {
        timestamp
    }
}

fun generateRandomPassword(length: Int): String {
    val chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*()-_=+[]{}|:,.<>?"
    return (1..length).map { chars.random() }.joinToString("")
}

fun Double.formatDecimals(digits: Int) = "%.${digits}f".format(this)
