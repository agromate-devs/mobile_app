package com.agromate.app.views.login

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.agromate.app.utils.TokenStorage
import com.agromate.app.utils.isValidString
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

class LoginViewModel : ViewModel() {
    private val repository = LoginRepository()

    private val _username = MutableStateFlow("")
    val username: StateFlow<String> = _username

    private val _password = MutableStateFlow("")
    val password: StateFlow<String> = _password

    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading

    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage

    private val _loginSuccess = MutableStateFlow(false)
    val loginSuccess: StateFlow<Boolean> = _loginSuccess

    fun setUsername(value: String) { _username.value = value }
    fun setPassword(value: String) { _password.value = value }
    fun clearError() { _errorMessage.value = null }

    fun login() {
        if (isValidString(_username.value) != null || isValidString(_password.value) != null) {
            _errorMessage.value = "Please fill in all fields"
            return
        }
        viewModelScope.launch {
            _isLoading.value = true
            val token = repository.login(_username.value, _password.value)
            _isLoading.value = false
            if (token.isEmpty()) {
                _errorMessage.value = "Login failed. Please check your credentials."
            } else {
                TokenStorage.setToken(token)
                _loginSuccess.value = true
            }
        }
    }
}
