package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
data class User(
    @SerialName("id")
    val id: Int,

    @SerialName("name")
    val name: String,

    @SerialName("username")
    val username: String,

    @SerialName("college")
    val college: String? = null,

    @SerialName("city")
    val city: String? = null,

    @SerialName("timezone")
    val timezone: String? = null,

    @SerialName("mood")
    val mood: String? = null,

    @SerialName("avatar_url")
    val avatarUrl: String? = null
)

@Serializable
data class UserSummary(
    @SerialName("id")
    val id: Int,

    @SerialName("name")
    val name: String,

    @SerialName("username")
    val username: String,

    @SerialName("avatar_url")
    val avatarUrl: String? = null
)

@Serializable
data class Session(
    @SerialName("user")
    val user: User,

    @SerialName("session_token")
    val sessionToken: String,

    @SerialName("session_expiration")
    val sessionExpiration: Long,

    @SerialName("refresh_token")
    val refreshToken: String
)
