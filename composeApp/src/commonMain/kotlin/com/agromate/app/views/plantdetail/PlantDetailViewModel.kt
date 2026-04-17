package com.agromate.app.views.plantdetail

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.agromate.app.models.Plant
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

class PlantDetailViewModel(val plant: Plant) : ViewModel() {
    private val repository = PlantDetailRepository()

    private val _message = MutableStateFlow<String?>(null)
    val message: StateFlow<String?> = _message

    private val _messageTitle = MutableStateFlow("")
    val messageTitle: StateFlow<String> = _messageTitle

    fun addToWishlist() {
        viewModelScope.launch {
            try {
                val result = repository.addToWishlist(plant.id)
                when (result) {
                    200 -> { _messageTitle.value = "Success"; _message.value = "Plant added to wishlist successfully." }
                    409 -> { _messageTitle.value = "Failed"; _message.value = "Plant already in wishlist." }
                    else -> { _messageTitle.value = "Error"; _message.value = "Failed to add plant to wishlist. Please try again." }
                }
            } catch (e: Exception) {
                _messageTitle.value = "Authentication Error"
                _message.value = "Please login to add plants to your wishlist."
            }
        }
    }

    fun clearMessage() { _message.value = null }
}
