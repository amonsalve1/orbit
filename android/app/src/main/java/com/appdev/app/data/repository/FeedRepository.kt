package com.appdev.app.data.repository

import com.appdev.app.data.model.FeedEntry
import com.appdev.app.data.remote.OrbitApiService
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class FeedRepository @Inject constructor(
    private val api: OrbitApiService
) {
    suspend fun getFeed(): Result<List<FeedEntry>> = runCatching {
        api.getFeed().feed
    }

    suspend fun markSeen(): Result<Unit> = runCatching {
        api.markFeedSeen()
    }
}
