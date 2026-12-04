package com.appdev.app.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.CheckInMethod
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.Padding
import com.appdev.app.viewmodel.LogViewModel

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun LogSheet(
    friendId: Int,
    name: String,
    onDismiss: () -> Unit,
    onLogged: () -> Unit,
    logViewModel: LogViewModel = hiltViewModel(key = "log-$friendId")
) {
    val uiState by logViewModel.uiState.collectAsStateWithLifecycle()

    OrbitSheet(onDismiss = onDismiss) {
        Text(
            text = "how did you and ${name.lowercase()} connect?",
            style = MaterialTheme.typography.titleLarge,
            modifier = Modifier.padding(bottom = Padding.large)
        )

        FlowRow(
            horizontalArrangement = Arrangement.spacedBy(Padding.small),
            verticalArrangement = Arrangement.spacedBy(Padding.small)
        ) {
            CheckInMethod.entries.forEach { method ->
                Chip(
                    text = method.label,
                    selected = uiState.selected == method,
                    onClick = { logViewModel.select(method) }
                )
            }
        }

        uiState.error?.let {
            Text(text = it, style = MaterialTheme.typography.bodyMedium, color = ErrorRed, modifier = Modifier.padding(top = Padding.medium))
        }

        PrimaryButton(
            text = "save log",
            onClick = { logViewModel.submit(friendId, onLogged) },
            enabled = uiState.canSubmit,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = Padding.section)
        )
    }
}
