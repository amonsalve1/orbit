package com.appdev.app.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.layerColor
import com.appdev.app.viewmodel.ReplyViewModel

@Composable
fun ReplySheet(
    shelfItem: ShelfItem,
    name: String,
    onDismiss: () -> Unit,
    onSent: () -> Unit,
    replyViewModel: ReplyViewModel = hiltViewModel(key = "reply-${shelfItem.id}")
) {
    val uiState by replyViewModel.uiState.collectAsStateWithLifecycle()

    OrbitSheet(onDismiss = onDismiss) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Padding.large)
        ) {
            Cover(item = shelfItem.item, width = 72.dp)
            Column {
                SectionLabel(shelfItem.shelf, color = layerColor(shelfItem.shelf))
                Text(text = shelfItem.item.title, style = MaterialTheme.typography.titleLarge)
                shelfItem.item.subtitle?.let {
                    Text(text = it, style = MaterialTheme.typography.bodyMedium, color = TextMuted)
                }
            }
        }

        OrbitTextField(
            value = uiState.text,
            onValueChange = replyViewModel::setText,
            placeholder = "reply to ${name.lowercase()}",
            singleLine = false,
            modifier = Modifier.padding(top = Padding.section)
        )

        uiState.error?.let {
            Text(text = it, style = MaterialTheme.typography.bodyMedium, color = ErrorRed, modifier = Modifier.padding(top = Padding.small))
        }

        PrimaryButton(
            text = "send",
            onClick = { replyViewModel.submit(shelfItem.id, onSent) },
            enabled = uiState.canSubmit,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = Padding.large)
        )
    }
}
