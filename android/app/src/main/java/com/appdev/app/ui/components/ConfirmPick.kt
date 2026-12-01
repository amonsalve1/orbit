package com.appdev.app.ui.components

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.spring
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.ArrowBackIos
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.appdev.app.data.model.CatalogItem
import com.appdev.app.data.model.SearchKind
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.layerColor
import com.appdev.app.util.rememberReduceMotion

@Composable
fun ConfirmPick(
    title: String,
    item: CatalogItem,
    sending: Boolean,
    note: String,
    onNoteChange: (String) -> Unit,
    action: String,
    enabled: Boolean,
    error: String?,
    onBack: () -> Unit,
    onConfirm: () -> Unit
) {
    val layer = SearchKind.from(item.kind).layer
    val glow = coverColor(item.title)
    val reduceMotion = rememberReduceMotion()
    val pop = remember(item.id) { Animatable(if (reduceMotion) 1f else 0.6f) }
    LaunchedEffect(item.id) {
        pop.animateTo(1f, spring(dampingRatio = 0.55f, stiffness = 300f))
    }

    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Box(modifier = Modifier.fillMaxWidth()) {
            IconCircleButton(
                icon = Icons.AutoMirrored.Outlined.ArrowBackIos,
                contentDescription = "back",
                onClick = onBack
            )
            SectionLabel(title, modifier = Modifier.align(Alignment.Center))
        }

        Box(
            modifier = Modifier
                .padding(vertical = Padding.section)
                .drawBehind {
                    drawCircle(
                        Brush.radialGradient(listOf(glow.copy(alpha = 0.35f), Color.Transparent)),
                        radius = size.maxDimension
                    )
                },
            contentAlignment = Alignment.Center
        ) {
            Cover(
                item = item,
                width = 190.dp,
                large = true,
                modifier = Modifier.graphicsLayer {
                    scaleX = pop.value
                    scaleY = pop.value
                }
            )
        }

        Text(text = item.title, style = MaterialTheme.typography.titleLarge, textAlign = TextAlign.Center)
        item.subtitle?.let {
            Text(text = it, style = MaterialTheme.typography.bodyLarge, color = TextMuted, textAlign = TextAlign.Center)
        }
        SectionLabel(layer, color = layerColor(layer), modifier = Modifier.padding(top = Padding.small))

        if (sending) {
            OrbitTextField(
                value = note,
                onValueChange = onNoteChange,
                placeholder = "add a note. it opens when they try it",
                modifier = Modifier.padding(top = Padding.section)
            )
        }

        error?.let {
            Text(text = it, style = MaterialTheme.typography.bodyMedium, color = ErrorRed, modifier = Modifier.padding(top = Padding.small))
        }

        PrimaryButton(
            text = action,
            onClick = onConfirm,
            enabled = enabled,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = Padding.medium)
        )
    }
}
