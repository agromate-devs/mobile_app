package com.agromate.app.views.profile

import androidx.lifecycle.ViewModel
import com.agromate.app.utils.TokenStorage
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow

class ProfileViewModel : ViewModel() {
    private val _logoutSuccess = MutableStateFlow(false)
    val logoutSuccess: StateFlow<Boolean> = _logoutSuccess

    fun logout() {
        TokenStorage.removeToken()
        _logoutSuccess.value = true
    }
}
