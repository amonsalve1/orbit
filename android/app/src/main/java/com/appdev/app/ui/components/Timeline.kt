package com.appdev.app.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.appdev.app.data.model.HomeDate
import com.appdev.app.data.model.OverlapEntry
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.util.shortDate
import java.time.LocalDate
import java.time.temporal.ChronoUnit

private val BarColors = listOf(Color(0xFFA3A9F2), Color(0xFF7A55C8), Color(0xFF8F9BFF), Color(0xFFB5689E))
private val NameWidth = 64.dp

@Composable
fun Timeline(
    home: HomeDate,
    overlaps: List<OverlapEntry>,
    modifier: Modifier = Modifier
) {
    val start = LocalDate.parse(home.startDate)
    val end = LocalDate.parse(home.endDate)
    val total = ChronoUnit.DAYS.between(start, end).coerceAtLeast(1).toFloat()

    fun fraction(date: String): Float {
        return (ChronoUnit.DAYS.between(start, LocalDate.parse(date)) / total).coerceIn(0f, 1f)
    }

    GlassCard(modifier = modifier) {
        Row {
            Box(modifier = Modifier.width(NameWidth))
            Text(text = shortDate(home.startDate), style = MaterialTheme.typography.bodyMedium, color = TextMuted, modifier = Modifier.weight(1f))
            Text(text = shortDate(home.endDate), style = MaterialTheme.typography.bodyMedium, color = TextMuted)
        }
        Column(
            modifier = Modifier.padding(top = Padding.small),
            verticalArrangement = Arrangement.spacedBy(Padding.medium)
        ) {
            Bar(name = "you", from = 0f, to = 1f, color = TextMain)
            overlaps.forEachIndexed { index, overlap ->
                Bar(
                    name = firstName(overlap.friend.name).lowercase(),
                    from = fraction(overlap.startDate),
                    to = fraction(overlap.endDate),
                    color = BarColors[index % BarColors.size]
                )
            }
        }
    }
}

@Composable
private fun Bar(name: String, from: Float, to: Float, color: Color) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(
            text = name,
            style = MaterialTheme.typography.bodyLarge,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            modifier = Modifier.width(NameWidth)
        )
        BoxWithConstraints(modifier = Modifier.weight(1f)) {
            Box(
                modifier = Modifier
                    .offset(x = maxWidth * from)
                    .width(maxWidth * (to - from).coerceAtLeast(0.03f))
                    .height(8.dp)
                    .clip(CircleShape)
                    .background(color)
            )
        }
    }
}
