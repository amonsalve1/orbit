package com.appdev.app.data.repository

import com.appdev.app.data.model.HomeDate
import com.appdev.app.data.model.HomeDateBody
import com.appdev.app.data.model.OverlapEntry
import com.appdev.app.data.model.Plan
import com.appdev.app.data.model.PlanBody
import com.appdev.app.data.remote.OrbitApiService
import java.time.LocalDate
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class PlanRepository @Inject constructor(
    private val api: OrbitApiService
) {
    suspend fun getHomeDates(): Result<List<HomeDate>> = runCatching {
        api.getHomeDates().homeDates
    }

    suspend fun saveHomeDates(existing: HomeDate?, start: LocalDate, end: LocalDate): Result<HomeDate> = runCatching {
        val body = HomeDateBody(start.toString(), end.toString())
        if (existing == null) api.addHomeDates(body) else api.updateHomeDates(existing.id, body)
    }

    suspend fun getOverlaps(): Result<List<OverlapEntry>> = runCatching {
        api.getOverlaps().overlaps
    }

    suspend fun getPlans(): Result<List<Plan>> = runCatching {
        api.getPlans().plans
    }

    suspend fun createPlan(friendId: Int, title: String, date: LocalDate): Result<Plan> = runCatching {
        api.createPlan(PlanBody(friendId, title, date.toString()))
    }

    suspend fun cancelPlan(id: Int): Result<Plan> = runCatching {
        api.cancelPlan(id)
    }
}
