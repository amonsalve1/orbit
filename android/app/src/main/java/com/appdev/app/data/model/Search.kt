package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

enum class SearchKind(val value: String, val tab: String, val layer: String) {
    MUSIC("music", "music", "listening"),
    BOOK("book", "books", "reading"),
    GAME("game", "games", "playing"),
    SHOW("show", "shows", "watching");

    val square: Boolean
        get() = this == MUSIC || this == GAME

    companion object {
        fun from(value: String): SearchKind = entries.firstOrNull { it.value == value } ?: MUSIC
    }
}

@Serializable
data class SearchResponse(
    @SerialName("results")
    val results: List<CatalogItem> = emptyList()
)

@Serializable
data class ShelfResponse(
    @SerialName("items")
    val items: List<ShelfItem> = emptyList()
)

@Serializable
data class ShelfBody(
    @SerialName("catalog_id")
    val catalogId: Int,

    @SerialName("shelf")
    val shelf: String
)

@Serializable
data class SendBody(
    @SerialName("receiver_id")
    val receiverId: Int,

    @SerialName("catalog_id")
    val catalogId: Int,

    @SerialName("note")
    val note: String
)
