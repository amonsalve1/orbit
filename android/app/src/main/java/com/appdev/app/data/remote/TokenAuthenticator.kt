package com.appdev.app.data.remote

import com.appdev.app.BuildConfig
import com.appdev.app.data.model.Session
import com.appdev.app.data.repository.SessionStore
import kotlinx.serialization.json.Json
import okhttp3.Authenticator
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import okhttp3.Response
import okhttp3.Route
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class TokenAuthenticator @Inject constructor(
    private val sessionStore: SessionStore,
    private val json: Json
) : Authenticator {

    private val client = OkHttpClient()

    override fun authenticate(route: Route?, response: Response): Request? {
        val sent = response.request.header("Authorization")?.removePrefix("Bearer ") ?: return null
        if (response.priorResponse != null) return null

        synchronized(this) {
            val current = sessionStore.session.value ?: return null

            // another call already refreshed
            if (current.sessionToken != sent) {
                return response.request.withToken(current.sessionToken)
            }

            val refreshed = refresh(current.refreshToken)
            if (refreshed == null) {
                sessionStore.logOut()
                return null
            }

            sessionStore.save(refreshed)
            return response.request.withToken(refreshed.sessionToken)
        }
    }

    private fun refresh(refreshToken: String): Session? {
        val request = Request.Builder()
            .url(BuildConfig.BASE_URL + "api/session/")
            .header("Authorization", "Bearer $refreshToken")
            .post(ByteArray(0).toRequestBody())
            .build()

        return runCatching {
            client.newCall(request).execute().use { response ->
                if (!response.isSuccessful) return null
                json.decodeFromString(Session.serializer(), response.body.string())
            }
        }.getOrNull()
    }

    private fun Request.withToken(token: String): Request {
        return newBuilder()
            .header("Authorization", "Bearer $token")
            .build()
    }
}
