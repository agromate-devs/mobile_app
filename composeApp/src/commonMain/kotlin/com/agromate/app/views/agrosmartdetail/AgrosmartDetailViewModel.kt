package com.agromate.app.views.agrosmartdetail

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.agromate.app.models.AgrosmartMetric
import com.agromate.app.models.OwnedAgrosmart
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

sealed class AgrosmartDetailDialog {
    object None : AgrosmartDetailDialog()
    data class ControlAction(val isHydrate: Boolean) : AgrosmartDetailDialog()
    data class Message(val title: String, val message: String) : AgrosmartDetailDialog()
    object ConfirmDelete : AgrosmartDetailDialog()
}

class AgrosmartDetailViewModel(val agrosmart: OwnedAgrosmart) : ViewModel() {
    private val repository = AgrosmartDetailRepository()

    private val _metrics = MutableStateFlow<List<AgrosmartMetric>>(emptyList())
    val metrics: StateFlow<List<AgrosmartMetric>> = _metrics

    private val _isLoading = MutableStateFlow(true)
    val isLoading: StateFlow<Boolean> = _isLoading

    private val _dialog = MutableStateFlow<AgrosmartDetailDialog>(AgrosmartDetailDialog.None)
    val dialog: StateFlow<AgrosmartDetailDialog> = _dialog

    private val _navigateToMain = MutableStateFlow(false)
    val navigateToMain: StateFlow<Boolean> = _navigateToMain

    val latestMetric: AgrosmartMetric? get() = _metrics.value.firstOrNull()

    init { loadMetrics() }

    fun loadMetrics() {
        viewModelScope.launch {
            _isLoading.value = true
            val data = repository.getMetricsHistory(agrosmart.macAddress)
            _metrics.value = data.sortedByDescending { it.time }
            _isLoading.value = false
        }
    }

    fun showControlDialog(isHydrate: Boolean) {
        _dialog.value = AgrosmartDetailDialog.ControlAction(isHydrate)
    }

    fun confirmControl(isHydrate: Boolean, durationMinutes: Int) {
        viewModelScope.launch {
            _dialog.value = AgrosmartDetailDialog.None
            val success = repository.controlAgrosmart(
                macAddress = agrosmart.macAddress,
                hydrateDuration = if (isHydrate) durationMinutes else 0,
                humidifyDuration = if (!isHydrate) durationMinutes else 0,
            )
            val action = if (isHydrate) "Hydration" else "Humidification"
            if (success) {
                _dialog.value = AgrosmartDetailDialog.Message("$action Started", "$action started successfully for $durationMinutes minutes!")
            } else {
                _dialog.value = AgrosmartDetailDialog.Message("$action Failed", "Failed to start ${action.lowercase()}. Please try again.")
            }
        }
    }

    fun showDeleteConfirmation() {
        _dialog.value = AgrosmartDetailDialog.ConfirmDelete
    }

    fun confirmDelete() {
        viewModelScope.launch {
            _dialog.value = AgrosmartDetailDialog.None
            val success = repository.deleteAgrosmart(agrosmart.macAddress)
            if (success) {
                _dialog.value = AgrosmartDetailDialog.Message("Deleted", "Agrosmart deleted successfully!")
                _navigateToMain.value = true
            } else {
                _dialog.value = AgrosmartDetailDialog.Message("Error", "Failed to delete Agrosmart.")
            }
        }
    }

    fun dismissDialog() { _dialog.value = AgrosmartDetailDialog.None }
    fun onNavigated() { _navigateToMain.value = false }
}
