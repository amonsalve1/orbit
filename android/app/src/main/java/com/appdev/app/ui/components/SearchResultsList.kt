package com.appdev.app.ui.components

import androidx.compose.animation.core.RepeatMode
import androidx.compose.animation.core.animateFloat
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.rememberInfiniteTransition
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.appdev.app.data.model.CatalogItem
import com.appdev.app.data.model.SearchKind
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.rememberReduceMotion
import com.appdev.app.viewmodel.SearchResults

@Composable
fun SearchResultsList(
    results: SearchResults,
    query: String,
    kind: SearchKind,
    onPick: (CatalogItem) -> Unit
) {
    when (results) {
        SearchResults.Idle -> Unit
        SearchResults.Loading -> repeat(4) { ShimmerRow() }
        is SearchResults.Found -> {
            TopResult(item = results.items.first(), onClick = { onPick(results.items.first()) })
            results.items.drop(1).forEach { item ->
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { onPick(item) },
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(Padding.medium)
                ) {
                    Cover(item = item, width = 54.dp)
                    Column(modifier = Modifier.weight(1f)) {
                        Text(text = item.title, style = MaterialTheme.typography.titleMedium, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        item.subtitle?.let {
                            Text(text = it, style = MaterialTheme.typography.bodyMedium, color = TextMuted, maxLines = 1, overflow = TextOverflow.Ellipsis)
                        }
                    }
                }
            }
        }

        SearchResults.Nothing -> Message(
            title = "nothing for \"$query\"",
            hint = when (kind) {
                SearchKind.MUSIC -> "check the spelling, or try the artist"
                SearchKind.BOOK -> "check the spelling, or try the author"
                else -> "check the spelling, or try the full title"
            }
        )

        SearchResults.Unavailable -> Message(
            title = "${kind.tab} search isn't set up yet",
            hint = "try another tab for now"
        )

        is SearchResults.Failed -> Message(title = results.message, hint = "", color = ErrorRed)
    }
}

@Composable
private fun TopResult(item: CatalogItem, onClick: () -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(18.dp))
            .background(Color.White.copy(alpha = 0.05f))
            .clickable(onClick = onClick)
            .padding(10.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Padding.large)
    ) {
        Cover(item = item, width = 84.dp)
        Column {
            SectionLabel("top result")
            Text(text = item.title, style = MaterialTheme.typography.titleLarge, maxLines = 2, overflow = TextOverflow.Ellipsis)
            item.subtitle?.let {
                Text(text = it, style = MaterialTheme.typography.bodyLarge, color = TextMuted, maxLines = 1)
            }
        }
    }
}

@Composable
private fun ShimmerRow() {
    val reduceMotion = rememberReduceMotion()
    val transition = rememberInfiniteTransition(label = "shimmer")
    val pulse by transition.animateFloat(
        initialValue = 0.04f,
        targetValue = 0.12f,
        animationSpec = infiniteRepeatable(tween(700), RepeatMode.Reverse),
        label = "alpha"
    )
    val fill = Color.White.copy(alpha = if (reduceMotion) 0.08f else pulse)

    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Padding.medium)
    ) {
        Box(modifier = Modifier.size(54.dp).clip(RoundedCornerShape(10.dp)).background(fill))
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Box(modifier = Modifier.width(160.dp).height(14.dp).clip(RoundedCornerShape(7.dp)).background(fill))
            Box(modifier = Modifier.width(100.dp).height(12.dp).clip(RoundedCornerShape(6.dp)).background(fill))
        }
    }
}

@Composable
private fun Message(title: String, hint: String, color: Color = Color.Unspecified) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .padding(top = 64.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.spacedBy(8.dp)
    ) {
        Text(text = title, style = MaterialTheme.typography.titleMedium, color = color, textAlign = TextAlign.Center)
        if (hint.isNotEmpty()) {
            Text(text = hint, style = MaterialTheme.typography.bodyMedium, color = TextMuted, textAlign = TextAlign.Center)
        }
    }
}
