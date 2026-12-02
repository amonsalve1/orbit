package com.appdev.app.data.repository

import com.appdev.app.data.model.CatalogItem
import com.appdev.app.data.model.Reply
import com.appdev.app.data.model.SearchKind
import com.appdev.app.data.model.Send
import com.appdev.app.data.model.SendBody
import com.appdev.app.data.model.ShelfBody
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.data.model.TextBody
import com.appdev.app.data.model.VerdictBody
import com.appdev.app.data.remote.OrbitApiService
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class ShelfRepository @Inject constructor(
    private val api: OrbitApiService
) {
    suspend fun search(kind: SearchKind, query: String): Result<List<CatalogItem>> = runCatching {
        api.search(kind.value, query).results
    }

    suspend fun getShelf(): Result<List<ShelfItem>> = runCatching {
        api.getShelf().items
    }

    suspend fun addToShelf(catalogId: Int, layer: String): Result<ShelfItem> = runCatching {
        api.addToShelf(ShelfBody(catalogId, layer))
    }

    suspend fun send(receiverId: Int, catalogId: Int, note: String): Result<Send> = runCatching {
        api.send(SendBody(receiverId, catalogId, note))
    }

    suspend fun reply(itemId: Int, text: String): Result<Reply> = runCatching {
        api.reply(itemId, TextBody(text))
    }

    suspend fun setVerdict(sendId: Int, verdict: String): Result<Send> = runCatching {
        api.setVerdict(sendId, VerdictBody(verdict))
    }
}
