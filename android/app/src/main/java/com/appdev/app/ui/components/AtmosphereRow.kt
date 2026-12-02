package com.appdev.app.ui.components

import androidx.compose.foundation.gestures.snapping.rememberSnapFlingBehavior
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.layerColor
import kotlin.math.abs

private val ItemWidth = 110.dp

@Composable
fun AtmosphereRow(
    layer: String,
    items: List<ShelfItem>
) {
    val listState = rememberLazyListState()
    val center by remember {
        derivedStateOf {
            val info = listState.layoutInfo
            (info.viewportStartOffset + info.viewportEndOffset) / 2f
        }
    }

    Column(modifier = Modifier.padding(top = Padding.section)) {
        SectionLabel(layer, color = layerColor(layer), modifier = Modifier.padding(horizontal = Padding.screen))

        LazyRow(
            state = listState,
            flingBehavior = rememberSnapFlingBehavior(listState),
            contentPadding = PaddingValues(horizontal = Padding.screen + 40.dp),
            horizontalArrangement = Arrangement.spacedBy(4.dp),
            modifier = Modifier.padding(top = Padding.medium)
        ) {
            itemsIndexed(items, key = { _, item -> item.id }) { index, item ->
                val focus by remember {
                    derivedStateOf {
                        val info = listState.layoutInfo.visibleItemsInfo.firstOrNull { it.index == index }
                        if (info == null) 0f else {
                            val mid = info.offset + info.size / 2f
                            (1f - abs(mid - center) / (info.size * 1.5f)).coerceIn(0f, 1f)
                        }
                    }
                }

                Column(
                    modifier = Modifier.width(ItemWidth),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Box(modifier = Modifier.height(72.dp), contentAlignment = Alignment.Center) {
                        MoonBall(
                            color = layerColor(layer),
                            size = 64.dp,
                            modifier = Modifier.graphicsLayer {
                                val scale = 0.55f + 0.45f * focus
                                scaleX = scale
                                scaleY = scale
                            }
                        )
                    }
                    Text(
                        text = listOfNotNull(item.item.title, item.item.subtitle).joinToString(", "),
                        style = MaterialTheme.typography.bodyMedium,
                        color = if (focus > 0.6f) TextMain else TextMuted,
                        textAlign = TextAlign.Center,
                        maxLines = 3,
                        overflow = TextOverflow.Ellipsis,
                        modifier = Modifier.padding(top = 8.dp)
                    )
                }
            }
        }
    }
}
