package com.agromate.app.views.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.agromate.app.models.OwnedAgrosmart
import com.agromate.app.utils.TokenStorage
import com.agromate.app.utils.getUsername
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

class HomeViewModel : ViewModel() {
    private val repository = HomeRepository()

    private val _agrosmarts = MutableStateFlow<List<OwnedAgrosmart>>(emptyList())
    val agrosmarts: StateFlow<List<OwnedAgrosmart>> = _agrosmarts

    private val _isLoading = MutableStateFlow(true)
    val isLoading: StateFlow<Boolean> = _isLoading

    val username: String
        get() {
            val token = TokenStorage.getToken() ?: return ""
            return try { getUsername(token) } catch (e: Exception) { "" }
        }

    init { loadAgrosmarts() }

    fun loadAgrosmarts() {
        viewModelScope.launch {
            _isLoading.value = true
            _agrosmarts.value = repository.getAgrosmarts()
            _isLoading.value = false
        }
    }

    suspend fun getMetrics(macAddress: String): Map<String, Any?>? =
        repository.getMetricsForAgrosmart(macAddress)
}
