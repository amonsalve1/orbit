package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
data class LoginBody(
    @SerialName("username")
    val username: String,

    @SerialName("password")
    val password: String
)

@Serializable
data class RegisterBody(
    @SerialName("name")
    val name: String,

    @SerialName("username")
    val username: String,

    @SerialName("password")
    val password: String
)

@Serializable
data class FriendRequestBody(
    @SerialName("username")
    val username: String
)

@Serializable
data class AnswerBody(
    @SerialName("accepted")
    val accepted: Boolean
)

@Serializable
data class TextBody(
    @SerialName("text")
    val text: String
)

@Serializable
data class MoodBody(
    @SerialName("mood")
    val mood: String
)

@Serializable
data class VerdictBody(
    @SerialName("verdict")
    val verdict: String
)
