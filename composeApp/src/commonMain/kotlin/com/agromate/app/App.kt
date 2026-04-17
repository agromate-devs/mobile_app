package com.agromate.app

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import com.agromate.app.navigation.AppNavigation

@Composable
fun App() {
    MaterialTheme(
        colorScheme = androidx.compose.material3.lightColorScheme(
            primary = Color(0xFF5CBB9A),
            secondary = Color(0xFF2ECC71),
            background = Color(0xFFF5F5F5),
        )
    ) {
        Surface {
            AppNavigation()
        }
    }
}
