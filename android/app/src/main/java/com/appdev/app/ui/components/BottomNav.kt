package com.appdev.app.ui.components

import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.spring
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import com.appdev.app.ui.navigation.Tab
import com.appdev.app.ui.theme.Line
import com.appdev.app.ui.theme.OnLight
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Sheet
import com.appdev.app.ui.theme.Sizes
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted

@Composable
fun BottomNav(
    selected: Tab,
    onSelect: (Tab) -> Unit,
    modifier: Modifier = Modifier
) {
    val shape = RoundedCornerShape(Sizes.nav / 2)

    BoxWithConstraints(
        modifier = modifier
            .padding(horizontal = Padding.navSide)
            .padding(bottom = Padding.navBottom)
            .fillMaxWidth()
            .height(Sizes.nav)
            .clip(shape)
            .background(Sheet.copy(alpha = 0.85f))
            .border(1.dp, Line, shape)
            .padding(6.dp)
    ) {
        val itemWidth = maxWidth / Tab.entries.size
        val pillOffset by animateDpAsState(
            targetValue = itemWidth * selected.ordinal,
            animationSpec = spring(dampingRatio = 0.8f, stiffness = 500f),
            label = "pill"
        )

        Box(
            modifier = Modifier
                .offset(x = pillOffset)
                .width(itemWidth)
                .fillMaxHeight()
                .clip(RoundedCornerShape(50))
                .background(TextMain)
        )

        Row(modifier = Modifier.fillMaxWidth()) {
            Tab.entries.forEach { tab ->
                val isSelected = tab == selected
                Column(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight()
                        .clickable(
                            interactionSource = remember { MutableInteractionSource() },
                            indication = null,
                            onClick = { onSelect(tab) }
                        ),
                    verticalArrangement = Arrangement.Center,
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Icon(
                        imageVector = tab.icon,
                        contentDescription = null,
                        tint = if (isSelected) OnLight else TextMuted,
                        modifier = Modifier.size(20.dp)
                    )
                    Text(
                        text = tab.title,
                        style = MaterialTheme.typography.labelSmall,
                        fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Normal,
                        color = if (isSelected) OnLight else TextMuted
                    )
                }
            }
        }
    }
}

@Preview
@Composable
private fun BottomNavPreview() {
    OrbitTheme {
        BottomNav(selected = Tab.SYSTEM, onSelect = {})
    }
}
