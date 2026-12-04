package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
data class Group(
    @SerialName("id")
    val id: Int,

    @SerialName("name")
    val name: String,

    @SerialName("timezone")
    val timezone: String? = null,

    @SerialName("members")
    val members: List<UserSummary> = emptyList()
)

@Serializable
data class GroupsResponse(
    @SerialName("groups")
    val groups: List<Group> = emptyList()
)

@Serializable
data class Answer(
    @SerialName("id")
    val id: Int,

    @SerialName("prompt_id")
    val promptId: Int,

    @SerialName("user")
    val user: UserSummary,

    @SerialName("photo_url")
    val photoUrl: String? = null,

    @SerialName("audio_url")
    val audioUrl: String? = null,

    @SerialName("timestamp")
    val timestamp: Long
)

@Serializable
data class Prompt(
    @SerialName("id")
    val id: Int,

    @SerialName("group_id")
    val groupId: Int,

    @SerialName("text")
    val text: String,

    @SerialName("week_start")
    val weekStart: String,

    @SerialName("answers")
    val answers: List<Answer> = emptyList()
)

@Serializable
data class PromptsResponse(
    @SerialName("prompts")
    val prompts: List<Prompt> = emptyList()
)

@Serializable
data class Clip(
    @SerialName("user")
    val user: UserSummary,

    @SerialName("audio_url")
    val audioUrl: String? = null,

    @SerialName("photo_url")
    val photoUrl: String? = null,

    @SerialName("timestamp")
    val timestamp: Long
)

@Serializable
data class Episode(
    @SerialName("prompt_id")
    val promptId: Int,

    @SerialName("text")
    val text: String,

    @SerialName("week_start")
    val weekStart: String,

    @SerialName("audio_url")
    val audioUrl: String? = null,

    @SerialName("clips")
    val clips: List<Clip> = emptyList()
)

@Serializable
data class EpisodesResponse(
    @SerialName("episodes")
    val episodes: List<Episode> = emptyList()
)

@Serializable
data class GroupBody(
    @SerialName("name")
    val name: String,

    @SerialName("timezone")
    val timezone: String? = null
)
