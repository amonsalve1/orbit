package com.appdev.app.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.appdev.app.data.model.SearchKind
import com.appdev.app.ui.theme.InputFill
import com.appdev.app.ui.theme.Line
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted

@Composable
fun KindTabs(
    selected: SearchKind,
    onSelect: (SearchKind) -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(22.dp))
            .background(InputFill)
            .padding(4.dp)
    ) {
        SearchKind.entries.forEach { kind ->
            val isSelected = kind == selected
            val shape = RoundedCornerShape(18.dp)
            Box(
                modifier = Modifier
                    .weight(1f)
                    .height(38.dp)
                    .clip(shape)
                    .background(if (isSelected) Color.White.copy(alpha = 0.1f) else Color.Transparent)
                    .border(1.dp, if (isSelected) Line else Color.Transparent, shape)
                    .clickable { onSelect(kind) },
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = kind.tab,
                    style = MaterialTheme.typography.bodyLarge,
                    color = if (isSelected) TextMain else TextMuted
                )
            }
        }
    }
}
