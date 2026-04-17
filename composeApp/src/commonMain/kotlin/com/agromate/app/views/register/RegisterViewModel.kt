package com.agromate.app.views.register

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.agromate.app.utils.checkValidEmail
import com.agromate.app.utils.checkValidPassword
import com.agromate.app.utils.isValidString
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

class RegisterViewModel : ViewModel() {
    private val repository = RegisterRepository()

    private val _email = MutableStateFlow("")
    val email: StateFlow<String> = _email

    private val _username = MutableStateFlow("")
    val username: StateFlow<String> = _username

    private val _password = MutableStateFlow("")
    val password: StateFlow<String> = _password

    private val _confirmPassword = MutableStateFlow("")
    val confirmPassword: StateFlow<String> = _confirmPassword

    private val _isLoading = MutableStateFlow(false)
    val isLoading: StateFlow<Boolean> = _isLoading

    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage

    private val _registerSuccess = MutableStateFlow(false)
    val registerSuccess: StateFlow<Boolean> = _registerSuccess

    fun setEmail(value: String) { _email.value = value }
    fun setUsername(value: String) { _username.value = value }
    fun setPassword(value: String) { _password.value = value }
    fun setConfirmPassword(value: String) { _confirmPassword.value = value }
    fun clearError() { _errorMessage.value = null }

    fun register() {
        val emailError = checkValidEmail(_email.value)
        val usernameError = isValidString(_username.value)
        val passwordError = checkValidPassword(_password.value)

        if (emailError != null) { _errorMessage.value = emailError; return }
        if (usernameError != null) { _errorMessage.value = usernameError; return }
        if (passwordError != null) { _errorMessage.value = passwordError; return }
        if (_password.value != _confirmPassword.value) {
            _errorMessage.value = "Passwords do not match"
            return
        }

        viewModelScope.launch {
            _isLoading.value = true
            val result = repository.register(_email.value, _username.value, _password.value)
            _isLoading.value = false
            if (result.isEmpty()) {
                _errorMessage.value = "Registration failed. Please try again."
            } else {
                _registerSuccess.value = true
            }
        }
    }
}
