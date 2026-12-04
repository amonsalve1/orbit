package com.appdev.app.data.repository

import android.content.Context
import androidx.core.content.edit
import com.appdev.app.data.model.Session
import com.appdev.app.data.model.User
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.serialization.json.Json
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class SessionStore @Inject constructor(
    @ApplicationContext context: Context,
    private val json: Json
) {
    private val prefs = context.getSharedPreferences("orbit", Context.MODE_PRIVATE)

    private val _session = MutableStateFlow(load())
    val session: StateFlow<Session?> = _session.asStateFlow()

    fun save(session: Session) {
        _session.value = session
        prefs.edit { putString(KEY, json.encodeToString(Session.serializer(), session)) }
    }

    fun updateUser(user: User) {
        _session.value?.let { save(it.copy(user = user)) }
    }

    fun logOut() {
        _session.value = null
        prefs.edit { remove(KEY) }
    }

    private fun load(): Session? {
        val raw = prefs.getString(KEY, null) ?: return null
        return runCatching { json.decodeFromString(Session.serializer(), raw) }.getOrNull()
    }

    private companion object {
        const val KEY = "session"
    }
}
