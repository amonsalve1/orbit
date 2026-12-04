package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

enum class CheckInMethod(val value: String, val label: String) {
    CALL("call", "call"),
    TEXT("text", "text"),
    FACETIME("facetime", "video call"),
    IN_PERSON("in person", "in person"),
    VISIT("visit", "visit"),
    OTHER("other", "other")
}

@Serializable
data class CheckInBody(
    @SerialName("friend_id")
    val friendId: Int,

    @SerialName("how")
    val how: String
)

@Serializable
data class CheckInResult(
    @SerialName("friend_id")
    val friendId: Int,

    @SerialName("signal_days")
    val signalDays: Int
)
