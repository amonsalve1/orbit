package com.appdev.app.util

import androidx.compose.ui.graphics.Color
import com.appdev.app.BuildConfig
import com.appdev.app.data.model.FeedEntry
import com.appdev.app.ui.theme.LayerListening
import com.appdev.app.ui.theme.LayerPlaying
import com.appdev.app.ui.theme.LayerReading
import com.appdev.app.ui.theme.LayerWatching
import com.appdev.app.ui.theme.TextMuted
import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId
import java.time.ZoneOffset
import java.time.ZonedDateTime
import java.time.format.DateTimeFormatter
import java.util.Locale

private val shortDateFormatter = DateTimeFormatter.ofPattern("MMM dd", Locale.US)
private val timeFormatter = DateTimeFormatter.ofPattern("h:mm a", Locale.US)

// api dates are yyyy-mm-dd
fun shortDate(apiDate: String): String {
    return runCatching { LocalDate.parse(apiDate).format(shortDateFormatter).lowercase() }
        .getOrDefault(apiDate)
}

fun daysAgo(days: Int?): String {
    return when (days) {
        null -> "no contact yet"
        0 -> "today"
        1 -> "1 day ago"
        else -> "$days days ago"
    }
}

fun timeAgo(epochSeconds: Long): String {
    val minutes = (System.currentTimeMillis() / 1000 - epochSeconds) / 60
    return when {
        minutes < 1 -> "just now"
        minutes < 60 -> "${minutes}m ago"
        minutes < 60 * 24 -> "${minutes / 60}h ago"
        else -> "${minutes / (60 * 24)}d ago"
    }
}

fun localTime(timezone: String?): String? {
    val zone = timezone?.let { runCatching { ZoneId.of(it) }.getOrNull() } ?: return null
    return ZonedDateTime.now(zone).format(timeFormatter)
}

fun FeedEntry.describe(): String {
    return when (kind) {
        "send" -> if (send?.locked == true) "sent a capsule with a note inside" else "sent you ${send?.item?.title}"
        "reply" -> "replied to your ${item?.item?.title}: ${reply?.text}"
        else -> "added ${item?.item?.title} to their atmosphere"
    }
}

fun firstName(name: String): String = name.substringBefore(" ")

fun initials(name: String): String {
    return name.split(" ").filter { it.isNotBlank() }.take(2).joinToString("") { it.first().uppercase() }
}

// uploads come back as /uploads/x
fun mediaUrl(path: String?): String? {
    if (path == null) return null
    return if (path.startsWith("http")) path else BuildConfig.BASE_URL.trimEnd('/') + path
}

fun layerFor(kind: String): String {
    return when (kind) {
        "music" -> "listening"
        "book" -> "reading"
        "game" -> "playing"
        "show" -> "watching"
        else -> kind
    }
}

fun layerColor(layer: String): Color {
    return when (layer) {
        "listening" -> LayerListening
        "playing" -> LayerPlaying
        "watching" -> LayerWatching
        "reading" -> LayerReading
        else -> TextMuted
    }
}

fun LocalDate.toUtcMillis(): Long = atStartOfDay(ZoneOffset.UTC).toInstant().toEpochMilli()

fun Long.toLocalDate(): LocalDate = Instant.ofEpochMilli(this).atZone(ZoneOffset.UTC).toLocalDate()
