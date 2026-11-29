package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
data class CatalogItem(
    @SerialName("id")
    val id: Int,

    @SerialName("kind")
    val kind: String,

    @SerialName("title")
    val title: String,

    @SerialName("subtitle")
    val subtitle: String? = null,

    @SerialName("image_url")
    val imageUrl: String? = null
)

@Serializable
data class ShelfItem(
    @SerialName("id")
    val id: Int,

    @SerialName("shelf")
    val shelf: String,

    @SerialName("item")
    val item: CatalogItem,

    @SerialName("timestamp")
    val timestamp: Long,

    @SerialName("you_both")
    val youBoth: Boolean? = null
)

@Serializable
data class Reply(
    @SerialName("id")
    val id: Int,

    @SerialName("item_id")
    val itemId: Int,

    @SerialName("sender")
    val sender: UserSummary,

    @SerialName("text")
    val text: String,

    @SerialName("timestamp")
    val timestamp: Long
)

@Serializable
data class Send(
    @SerialName("id")
    val id: Int,

    @SerialName("sender")
    val sender: UserSummary,

    @SerialName("receiver")
    val receiver: UserSummary,

    @SerialName("item")
    val item: CatalogItem,

    @SerialName("note")
    val note: String? = null,

    @SerialName("locked")
    val locked: Boolean = false,

    @SerialName("verdict")
    val verdict: String? = null,

    @SerialName("timestamp")
    val timestamp: Long
)
