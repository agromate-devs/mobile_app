package com.agromate.app.utils

import com.russhwolf.settings.Settings

object TokenStorage {
    private val settings: Settings = Settings()

    fun getToken(): String? = settings.getStringOrNull("authToken")

    fun setToken(token: String) = settings.putString("authToken", token)

    fun removeToken() = settings.remove("authToken")
}
