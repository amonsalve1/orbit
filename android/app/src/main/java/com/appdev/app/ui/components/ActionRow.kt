package com.appdev.app.ui.components

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.appdev.app.ui.theme.Padding

@Composable
fun ActionRow(
    label: String,
    value: String,
    action: String,
    onAction: () -> Unit,
    primary: Boolean = false
) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Column(modifier = Modifier.weight(1f)) {
            SectionLabel(label)
            Text(
                text = value,
                style = MaterialTheme.typography.titleMedium,
                modifier = Modifier.padding(top = 4.dp)
            )
        }
        Spacer(modifier = Modifier.width(Padding.medium))
        if (primary) {
            PrimaryButton(text = action, onClick = onAction)
        } else {
            SecondaryButton(text = action, onClick = onAction)
        }
    }
}
