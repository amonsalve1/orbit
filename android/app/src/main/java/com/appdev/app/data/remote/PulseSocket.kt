package com.appdev.app.data.remote

import com.appdev.app.BuildConfig
import com.appdev.app.data.model.UserSummary
import io.socket.client.IO
import io.socket.client.Socket
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.serialization.json.Json
import org.json.JSONObject
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class PulseSocket @Inject constructor(
    private val json: Json
) {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private var socket: Socket? = null
    private var heartbeat: Job? = null

    private val _here = MutableStateFlow<Set<Int>>(emptySet())
    val here: StateFlow<Set<Int>> = _here.asStateFlow()

    private val _pulses = MutableSharedFlow<UserSummary>(extraBufferCapacity = 8)
    val pulses: SharedFlow<UserSummary> = _pulses.asSharedFlow()

    fun connect(token: String) {
        disconnect()

        val options = IO.Options.builder()
            .setAuth(mapOf("token" to token))
            .setTransports(arrayOf("websocket"))
            .build()

        socket = IO.socket(BuildConfig.BASE_URL, options).apply {
            on("presence") { args ->
                val body = args.firstOrNull() as? JSONObject ?: return@on
                val userId = body.optInt("user_id")
                val isHere = body.optBoolean("here")
                _here.update { if (isHere) it + userId else it - userId }
            }
            on("pulse") { args ->
                val from = (args.firstOrNull() as? JSONObject)?.optJSONObject("from") ?: return@on
                runCatching { json.decodeFromString(UserSummary.serializer(), from.toString()) }
                    .onSuccess { _pulses.tryEmit(it) }
            }
            connect()
        }

        heartbeat = scope.launch {
            while (isActive) {
                delay(20_000)
                socket?.emit("heartbeat")
            }
        }
    }

    fun pulse(friendId: Int) {
        socket?.emit("pulse", JSONObject().put("to", friendId))
    }

    fun disconnect() {
        heartbeat?.cancel()
        socket?.disconnect()
        socket?.off()
        socket = null
        _here.value = emptySet()
    }
}
