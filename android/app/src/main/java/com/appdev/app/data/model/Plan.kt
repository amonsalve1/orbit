package com.appdev.app.data.model

import kotlinx.serialization.SerialName
import kotlinx.serialization.Serializable

@Serializable
data class HomeDate(
    @SerialName("id")
    val id: Int,

    @SerialName("user_id")
    val userId: Int,

    @SerialName("start_date")
    val startDate: String,

    @SerialName("end_date")
    val endDate: String
)

@Serializable
data class HomeDatesResponse(
    @SerialName("home_dates")
    val homeDates: List<HomeDate> = emptyList()
)

@Serializable
data class OverlapEntry(
    @SerialName("friend")
    val friend: UserSummary,

    @SerialName("start_date")
    val startDate: String,

    @SerialName("end_date")
    val endDate: String,

    @SerialName("days")
    val days: Int
)

@Serializable
data class OverlapsResponse(
    @SerialName("overlaps")
    val overlaps: List<OverlapEntry> = emptyList()
)

@Serializable
data class Plan(
    @SerialName("id")
    val id: Int,

    @SerialName("title")
    val title: String,

    @SerialName("date")
    val date: String? = null,

    @SerialName("creator")
    val creator: UserSummary,

    @SerialName("friend")
    val friend: UserSummary
)

@Serializable
data class PlansResponse(
    @SerialName("plans")
    val plans: List<Plan> = emptyList()
)

@Serializable
data class HomeDateBody(
    @SerialName("start_date")
    val startDate: String,

    @SerialName("end_date")
    val endDate: String
)

@Serializable
data class PlanBody(
    @SerialName("friend_id")
    val friendId: Int,

    @SerialName("title")
    val title: String,

    @SerialName("date")
    val date: String
)
