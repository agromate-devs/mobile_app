package com.agromate.app.views.search

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.agromate.app.models.Plant
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

class SearchViewModel : ViewModel() {
    private val repository = SearchRepository()

    private val _plants = MutableStateFlow<List<Plant>>(emptyList())
    val plants: StateFlow<List<Plant>> = _plants

    private val _isLoading = MutableStateFlow(true)
    val isLoading: StateFlow<Boolean> = _isLoading

    init { loadPlants() }

    fun loadPlants() {
        viewModelScope.launch {
            _isLoading.value = true
            _plants.value = repository.getPlants()
            _isLoading.value = false
        }
    }
}
