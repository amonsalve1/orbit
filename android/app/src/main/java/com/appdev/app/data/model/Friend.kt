package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
data class Friend(
    @SerialName("id")
    val id: Int,

    @SerialName("name")
    val name: String,

    @SerialName("username")
    val username: String,

    @SerialName("city")
    val city: String? = null,

    @SerialName("timezone")
    val timezone: String? = null,

    @SerialName("mood")
    val mood: String? = null,

    @SerialName("avatar_url")
    val avatarUrl: String? = null,

    @SerialName("signal_days")
    val signalDays: Int? = null,

    @SerialName("here_now")
    val hereNow: Boolean = false,

    @SerialName("has_new")
    val hasNew: Boolean = false
)

@Serializable
data class FriendRequest(
    @SerialName("id")
    val id: Int,

    @SerialName("sender")
    val sender: UserSummary
)

@Serializable
data class FriendsResponse(
    @SerialName("friends")
    val friends: List<Friend> = emptyList(),

    @SerialName("requests")
    val requests: List<FriendRequest> = emptyList()
)

@Serializable
data class Friendship(
    @SerialName("id")
    val id: Int,

    @SerialName("sender")
    val sender: UserSummary,

    @SerialName("receiver")
    val receiver: UserSummary,

    @SerialName("accepted")
    val accepted: Boolean? = null,

    @SerialName("timestamp")
    val timestamp: Long,

    @SerialName("check_in_days")
    val checkInDays: Int? = null
)
