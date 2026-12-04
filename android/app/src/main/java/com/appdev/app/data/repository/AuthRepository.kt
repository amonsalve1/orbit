package com.appdev.app.data.repository

import com.appdev.app.data.model.LoginBody
import com.appdev.app.data.model.RegisterBody
import com.appdev.app.data.model.Session
import com.appdev.app.data.remote.OrbitApiService
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class AuthRepository @Inject constructor(
    private val api: OrbitApiService,
    private val sessionStore: SessionStore
) {
    val session = sessionStore.session

    suspend fun login(username: String, password: String): Result<Session> = runCatching {
        api.login(LoginBody(username, password)).also(sessionStore::save)
    }

    suspend fun register(name: String, username: String, password: String): Result<Session> = runCatching {
        api.register(RegisterBody(name, username, password)).also(sessionStore::save)
    }

    fun logOut() {
        sessionStore.logOut()
    }
}
