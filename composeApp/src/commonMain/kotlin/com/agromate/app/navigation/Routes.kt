package com.agromate.app.navigation

import kotlinx.serialization.Serializable

@Serializable
object LoginRoute

@Serializable
object RegisterRoute

@Serializable
object MainRoute

// Navigation state for passing objects between screens
object NavigationState {
    var selectedPlant: com.agromate.app.models.Plant? = null
    var selectedAgrosmart: com.agromate.app.models.OwnedAgrosmart? = null
    var pairingMacAddress: String? = null
    var pairingEspPassword: String? = null
}
