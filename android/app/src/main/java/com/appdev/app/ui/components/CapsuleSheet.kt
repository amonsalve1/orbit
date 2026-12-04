package com.appdev.app.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.Send
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.viewmodel.CapsuleViewModel

private val Verdicts = listOf("loved it", "tried it", "not for me")

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun CapsuleSheet(
    send: Send,
    onDismiss: () -> Unit,
    capsuleViewModel: CapsuleViewModel = hiltViewModel(key = "capsule-${send.id}")
) {
    val uiState by capsuleViewModel.uiState.collectAsStateWithLifecycle()
    val shown = uiState.opened ?: send
    val from = firstName(send.sender.name).lowercase()

    OrbitSheet(onDismiss = onDismiss) {
        Column(
            modifier = Modifier.fillMaxWidth(),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            SectionLabel("$from sent you a capsule")
            Cover(item = shown.item, width = 170.dp, large = true, modifier = Modifier.padding(vertical = Padding.section))
            Text(text = shown.item.title, style = MaterialTheme.typography.titleLarge, textAlign = TextAlign.Center)
            shown.item.subtitle?.let {
                Text(text = it, style = MaterialTheme.typography.bodyLarge, color = TextMuted)
            }

            GlassCard(modifier = Modifier.padding(top = Padding.section)) {
                SectionLabel("their note")
                Text(
                    text = if (shown.locked) "opens when you try it" else shown.note.orEmpty().ifBlank { "no note" },
                    style = MaterialTheme.typography.bodyLarge,
                    color = if (shown.locked) TextMuted else MaterialTheme.colorScheme.onSurface,
                    modifier = Modifier.padding(top = 4.dp)
                )
            }

            if (shown.verdict == null) {
                FlowRow(
                    modifier = Modifier.padding(top = Padding.section),
                    horizontalArrangement = Arrangement.spacedBy(Padding.small)
                ) {
                    Verdicts.forEach { verdict ->
                        Chip(text = verdict, selected = false, onClick = { capsuleViewModel.setVerdict(send.id, verdict) })
                    }
                }
            } else {
                Text(
                    text = "you said: ${shown.verdict}",
                    style = MaterialTheme.typography.bodyLarge,
                    color = TextMuted,
                    modifier = Modifier.padding(top = Padding.section)
                )
            }

            uiState.error?.let {
                Text(text = it, style = MaterialTheme.typography.bodyMedium, color = ErrorRed, modifier = Modifier.padding(top = Padding.small))
            }
        }
    }
}
