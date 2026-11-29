package com.appdev.app

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.ui.components.OrbitBackground
import com.appdev.app.ui.screens.LoginScreen
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.viewmodel.RootViewModel
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            OrbitTheme {
                Root()
            }
        }
    }
}

@Composable
private fun Root(rootViewModel: RootViewModel = hiltViewModel()) {
    val session by rootViewModel.session.collectAsStateWithLifecycle()

    if (session == null) {
        LoginScreen()
    } else {
        OrbitBackground {
            Box(modifier = Modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
                Text("orbit")
            }
        }
    }
}
