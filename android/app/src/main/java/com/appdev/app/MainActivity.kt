package com.appdev.app

import android.graphics.Color
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.ui.navigation.AppNavigation
import com.appdev.app.ui.screens.LoginScreen
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.viewmodel.RootViewModel
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(
            statusBarStyle = SystemBarStyle.dark(Color.TRANSPARENT),
            navigationBarStyle = SystemBarStyle.dark(Color.TRANSPARENT)
        )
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
        AppNavigation()
    }
}
