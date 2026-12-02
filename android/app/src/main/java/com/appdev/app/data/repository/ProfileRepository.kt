package com.appdev.app.data.repository

import com.appdev.app.data.model.MoodBody
import com.appdev.app.data.model.User
import com.appdev.app.data.remote.OrbitApiService
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class ProfileRepository @Inject constructor(
    private val api: OrbitApiService,
    private val sessionStore: SessionStore
) {
    suspend fun refreshMe(): Result<User> = runCatching {
        api.getMe().also(sessionStore::updateUser)
    }

    suspend fun setMood(mood: String): Result<User> = runCatching {
        api.setMood(MoodBody(mood)).also(sessionStore::updateUser)
    }
}
