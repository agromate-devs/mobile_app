package com.agromate.app.utils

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

fun parseJwt(token: String): Map<String, Any?> {
    val parts = token.split(".")
    if (parts.size != 3) throw IllegalArgumentException("Invalid token")
    val payload = decodeBase64Url(parts[1])
    return parseJsonObject(payload)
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

/** Minimal JSON object parser — returns a flat Map<String, Any?> */
fun parseJsonObject(json: String): Map<String, Any?> {
    val result = mutableMapOf<String, Any?>()
    // Remove outer braces
    val content = json.trim().removePrefix("{").removeSuffix("}")
    var i = 0
    while (i < content.length) {
        // Skip whitespace/commas
        while (i < content.length && (content[i] == ',' || content[i] == ' ' || content[i] == '\n' || content[i] == '\r' || content[i] == '\t')) i++
        if (i >= content.length) break
        // Parse key
        if (content[i] != '"') { i++; continue }
        val keyStart = i + 1
        i++
        while (i < content.length && content[i] != '"') i++
        val key = content.substring(keyStart, i)
        i++ // skip closing quote
        // Skip colon
        while (i < content.length && content[i] != ':') i++
        i++ // skip colon
        // Skip whitespace
        while (i < content.length && (content[i] == ' ' || content[i] == '\n')) i++
        // Parse value
        val value = when {
            content[i] == '"' -> {
                val start = i + 1; i++
                while (i < content.length && content[i] != '"') i++
                val v = content.substring(start, i)
                i++ // skip closing quote
                v
            }
            content[i] == '{' -> {
                val start = i; var depth = 0
                while (i < content.length) {
                    if (content[i] == '{') depth++ else if (content[i] == '}') { depth--; if (depth == 0) { i++; break } }
                    i++
                }
                content.substring(start, i)
            }
            content[i] == '[' -> {
                val start = i; var depth = 0
                while (i < content.length) {
                    if (content[i] == '[') depth++ else if (content[i] == ']') { depth--; if (depth == 0) { i++; break } }
                    i++
                }
                content.substring(start, i)
            }
            else -> {
                val start = i
                while (i < content.length && content[i] != ',' && content[i] != '}') i++
                val raw = content.substring(start, i).trim()
                when {
                    raw == "true" -> true
                    raw == "false" -> false
                    raw == "null" -> null
                    raw.contains('.') -> raw.toDoubleOrNull() ?: raw
                    else -> raw.toLongOrNull() ?: raw
                }
            }
        }
        result[key] = value
    }
    return result
}

fun getUsername(token: String): String {
    val payload = parseJwt(token)
    return payload["username"]?.toString() ?: ""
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
