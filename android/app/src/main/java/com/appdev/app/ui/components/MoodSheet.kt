package com.appdev.app.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.Mood
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.Line
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.viewmodel.MoodViewModel

@Composable
fun MoodSheet(
    current: Mood,
    onDismiss: () -> Unit,
    onSaved: () -> Unit,
    moodViewModel: MoodViewModel = hiltViewModel()
) {
    val uiState by moodViewModel.uiState.collectAsStateWithLifecycle()
    val shown = uiState.selected ?: current

    OrbitSheet(onDismiss = onDismiss) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(modifier = Modifier.weight(1f)) {
                SectionLabel("how are you")
                Text(
                    text = "feeling ${shown.label}",
                    style = MaterialTheme.typography.titleLarge,
                    modifier = Modifier.padding(top = 4.dp)
                )
            }
            Planet(mood = shown, size = 64.dp, showFace = true, rim = shown.color)
        }

        Column(
            modifier = Modifier.padding(top = Padding.section),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Mood.entries.chunked(4).forEach { row ->
                Row(modifier = Modifier.fillMaxWidth()) {
                    row.forEach { mood ->
                        val selected = mood == shown
                        val shape = RoundedCornerShape(16.dp)
                        Column(
                            modifier = Modifier
                                .weight(1f)
                                .clip(shape)
                                .background(if (selected) Color.White.copy(alpha = 0.08f) else Color.Transparent)
                                .border(1.dp, if (selected) Line else Color.Transparent, shape)
                                .clickable { moodViewModel.select(mood) }
                                .padding(vertical = 10.dp),
                            horizontalAlignment = Alignment.CenterHorizontally
                        ) {
                            Planet(mood = mood, size = 34.dp)
                            Text(
                                text = mood.label,
                                style = MaterialTheme.typography.bodyMedium,
                                color = if (selected) TextMain else TextMuted,
                                modifier = Modifier.padding(top = 6.dp)
                            )
                        }
                    }
                }
            }
        }

        uiState.error?.let {
            Text(text = it, style = MaterialTheme.typography.bodyMedium, color = ErrorRed, modifier = Modifier.padding(top = Padding.small))
        }

        PrimaryButton(
            text = "set mood",
            onClick = { moodViewModel.save(onSaved) },
            enabled = !uiState.isSubmitting,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = Padding.large)
        )
    }
}
