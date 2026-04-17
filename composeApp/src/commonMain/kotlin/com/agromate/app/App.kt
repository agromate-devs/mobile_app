package com.agromate.app

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.tooling.preview.Preview

@Composable
fun App() {
    MaterialTheme {
        Surface {
            Text(text = "Agromate Mobile App")
        }
    }
}

@Preview
@Composable
private fun AppPreview() {
    App()
}
