package com.agromate.app.views.wishlist

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.agromate.app.models.Plant
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

class WishlistViewModel : ViewModel() {
    private val repository = WishlistRepository()

    private val _plants = MutableStateFlow<List<Plant>>(emptyList())
    val plants: StateFlow<List<Plant>> = _plants

    private val _isLoading = MutableStateFlow(true)
    val isLoading: StateFlow<Boolean> = _isLoading

    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage

    init { loadPlants() }

    fun loadPlants() {
        viewModelScope.launch {
            _isLoading.value = true
            _plants.value = repository.getWishlist()
            _isLoading.value = false
        }
    }

    fun removePlant(plant: Plant) {
        viewModelScope.launch {
            val success = repository.removePlant(plant.id)
            if (success) {
                _plants.value = _plants.value.filter { it.id != plant.id }
            } else {
                _errorMessage.value = "Failed to remove plant from wishlist. Please try again."
            }
        }
    }

    fun clearError() { _errorMessage.value = null }
}
