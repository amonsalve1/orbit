package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
data class Overlap(
    @SerialName("start")
    val start: String,

    @SerialName("end")
    val end: String,

    @SerialName("days")
    val days: Int
)

@Serializable
data class Question(
    @SerialName("id")
    val id: Int,

    @SerialName("text")
    val text: String,

    @SerialName("mine")
    val mine: String? = null,

    @SerialName("theirs")
    val theirs: String? = null
)

@Serializable
data class Moon(
    @SerialName("kind")
    val kind: String,

    @SerialName("title")
    val title: String,

    @SerialName("timestamp")
    val timestamp: Long
)

@Serializable
data class FriendPage(
    @SerialName("id")
    val id: Int,

    @SerialName("name")
    val name: String,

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

    @SerialName("overlap")
    val overlap: Overlap? = null,

    @SerialName("shelf")
    val shelf: List<ShelfItem> = emptyList(),

    @SerialName("sends")
    val sends: List<Send> = emptyList(),

    @SerialName("question")
    val question: Question? = null,

    @SerialName("moons")
    val moons: List<Moon> = emptyList()
)
