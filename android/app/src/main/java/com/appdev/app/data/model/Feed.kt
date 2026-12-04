package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
data class FeedEntry(
    @SerialName("kind")
    val kind: String,

    @SerialName("timestamp")
    val timestamp: Long,

    @SerialName("user")
    val user: UserSummary? = null,

    @SerialName("item")
    val item: ShelfItem? = null,

    @SerialName("reply")
    val reply: Reply? = null,

    @SerialName("send")
    val send: Send? = null
) {
    val from: UserSummary?
        get() = user ?: reply?.sender ?: send?.sender

    val title: String?
        get() = item?.item?.title ?: send?.item?.title
}

@Serializable
data class FeedResponse(
    @SerialName("last_feed_at")
    val lastFeedAt: Long? = null,

    @SerialName("feed")
    val feed: List<FeedEntry> = emptyList()
)
