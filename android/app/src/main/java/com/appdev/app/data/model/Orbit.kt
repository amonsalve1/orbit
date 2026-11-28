package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
data class OrbitFriend(
    @SerialName("friendship_id")
    val friendshipId: Int,

    @SerialName("friend_id")
    val friendId: Int,

    @SerialName("name")
    val name: String,

    @SerialName("username")
    val username: String,

    @SerialName("mood")
    val mood: String? = null,

    @SerialName("last_connected")
    val lastConnected: String? = null,

    @SerialName("has_interacted")
    val hasInteracted: Boolean = false,

    @SerialName("days_since")
    val daysSince: Int = 0,

    @SerialName("check_in_days")
    val checkInDays: Int = 14,

    @SerialName("status")
    val status: String = "on_track"
)

@Serializable
data class OrbitResponse(
    @SerialName("friends")
    val friends: List<OrbitFriend> = emptyList()
)

enum class Ring(val label: String) {
    INNER("≤3D"),
    MIDDLE("≤9D"),
    OUTER("10+");

    companion object {
        fun from(daysSince: Int): Ring {
            return when {
                daysSince <= 3 -> INNER
                daysSince <= 9 -> MIDDLE
                else -> OUTER
            }
        }
    }
}

val OrbitFriend.ring: Ring
    get() = Ring.from(daysSince)

val OrbitFriend.initials: String
    get() = name.split(" ").filter { it.isNotBlank() }.take(2).joinToString("") { it.first().uppercase() }
