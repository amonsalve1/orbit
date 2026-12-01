package com.appdev.app.ui.components

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.layerColor

@Composable
fun MoonRow(
    items: List<ShelfItem>,
    onClick: (ShelfItem) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceEvenly,
        verticalAlignment = Alignment.Top
    ) {
        items.forEachIndexed { index, item ->
            val center = items.size == 3 && index == 1
            Column(
                modifier = Modifier
                    .weight(1f)
                    .clickable { onClick(item) }
                    .padding(top = if (center) 0.dp else 10.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                MoonBall(color = layerColor(item.shelf), size = if (center) 56.dp else 42.dp)
                Text(
                    text = item.item.title,
                    style = MaterialTheme.typography.bodyLarge,
                    textAlign = TextAlign.Center,
                    maxLines = 2,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.padding(top = 10.dp)
                )
                Text(
                    text = item.shelf,
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextMuted
                )
            }
        }
    }
}
