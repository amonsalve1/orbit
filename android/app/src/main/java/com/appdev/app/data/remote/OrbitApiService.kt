package com.appdev.app.data.remote

import com.appdev.app.data.model.Answer
import com.appdev.app.data.model.AnswerBody
import com.appdev.app.data.model.CheckInBody
import com.appdev.app.data.model.CheckInResult
import com.appdev.app.data.model.EpisodesResponse
import com.appdev.app.data.model.FeedResponse
import com.appdev.app.data.model.FriendPage
import com.appdev.app.data.model.FriendRequestBody
import com.appdev.app.data.model.Friendship
import com.appdev.app.data.model.Group
import com.appdev.app.data.model.GroupBody
import com.appdev.app.data.model.GroupsResponse
import com.appdev.app.data.model.FriendsResponse
import com.appdev.app.data.model.HomeDate
import com.appdev.app.data.model.HomeDateBody
import com.appdev.app.data.model.HomeDatesResponse
import com.appdev.app.data.model.LoginBody
import com.appdev.app.data.model.MoodBody
import com.appdev.app.data.model.OrbitResponse
import com.appdev.app.data.model.OverlapsResponse
import com.appdev.app.data.model.Plan
import com.appdev.app.data.model.PlanBody
import com.appdev.app.data.model.PlansResponse
import com.appdev.app.data.model.Prompt
import com.appdev.app.data.model.PromptsResponse
import com.appdev.app.data.model.Question
import com.appdev.app.data.model.RegisterBody
import com.appdev.app.data.model.Reply
import com.appdev.app.data.model.SearchResponse
import com.appdev.app.data.model.Send
import com.appdev.app.data.model.SendBody
import com.appdev.app.data.model.Session
import com.appdev.app.data.model.ShelfBody
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.data.model.ShelfResponse
import com.appdev.app.data.model.TextBody
import com.appdev.app.data.model.User
import com.appdev.app.data.model.VerdictBody
import okhttp3.MultipartBody
import retrofit2.http.Body
import retrofit2.http.DELETE
import retrofit2.http.GET
import retrofit2.http.Multipart
import retrofit2.http.PATCH
import retrofit2.http.POST
import retrofit2.http.Part
import retrofit2.http.Path
import retrofit2.http.Query

interface OrbitApiService {

    @POST("api/register/")
    suspend fun register(@Body body: RegisterBody): Session

    @POST("api/login/")
    suspend fun login(@Body body: LoginBody): Session

    @GET("api/orbit/")
    suspend fun getOrbit(): OrbitResponse

    @GET("api/friends/")
    suspend fun getFriends(): FriendsResponse

    @POST("api/friends/")
    suspend fun sendFriendRequest(@Body body: FriendRequestBody): Friendship

    @POST("api/friends/{id}/")
    suspend fun answerFriendRequest(
        @Path("id") friendshipId: Int,
        @Body body: AnswerBody
    ): Friendship

    @DELETE("api/friends/{id}/")
    suspend fun removeFriend(@Path("id") userId: Int): Friendship

    @GET("api/feed/")
    suspend fun getFeed(): FeedResponse

    @POST("api/feed/seen/")
    suspend fun markFeedSeen()

    @GET("api/users/{id}/")
    suspend fun getFriendPage(@Path("id") userId: Int): FriendPage

    @POST("api/checkins/")
    suspend fun checkIn(@Body body: CheckInBody): CheckInResult

    @POST("api/questions/{id}/answer/")
    suspend fun answerQuestion(
        @Path("id") questionId: Int,
        @Body body: TextBody
    ): Question

    @GET("api/search/")
    suspend fun search(
        @Query("kind") kind: String,
        @Query("q") query: String
    ): SearchResponse

    @GET("api/shelf/")
    suspend fun getShelf(): ShelfResponse

    @POST("api/shelf/")
    suspend fun addToShelf(@Body body: ShelfBody): ShelfItem

    @POST("api/sends/")
    suspend fun send(@Body body: SendBody): Send

    @POST("api/shelf/{id}/replies/")
    suspend fun reply(
        @Path("id") itemId: Int,
        @Body body: TextBody
    ): Reply

    @GET("api/me/")
    suspend fun getMe(): User

    @POST("api/me/mood/")
    suspend fun setMood(@Body body: MoodBody): User

    @Multipart
    @POST("api/me/photo/")
    suspend fun uploadPhoto(@Part photo: MultipartBody.Part): User

    @POST("api/sends/{id}/verdict/")
    suspend fun setVerdict(
        @Path("id") sendId: Int,
        @Body body: VerdictBody
    ): Send

    @GET("api/home-dates/")
    suspend fun getHomeDates(): HomeDatesResponse

    @POST("api/home-dates/")
    suspend fun addHomeDates(@Body body: HomeDateBody): HomeDate

    @PATCH("api/home-dates/{id}/")
    suspend fun updateHomeDates(
        @Path("id") id: Int,
        @Body body: HomeDateBody
    ): HomeDate

    @GET("api/overlaps/")
    suspend fun getOverlaps(): OverlapsResponse

    @GET("api/plans/")
    suspend fun getPlans(): PlansResponse

    @POST("api/plans/")
    suspend fun createPlan(@Body body: PlanBody): Plan

    @DELETE("api/plans/{id}/")
    suspend fun cancelPlan(@Path("id") id: Int): Plan

    @GET("api/groups/")
    suspend fun getGroups(): GroupsResponse

    @POST("api/groups/")
    suspend fun createGroup(@Body body: GroupBody): Group

    @POST("api/groups/{id}/members/")
    suspend fun addMember(
        @Path("id") groupId: Int,
        @Body body: FriendRequestBody
    ): Group

    @GET("api/groups/{id}/prompts/")
    suspend fun getPrompts(@Path("id") groupId: Int): PromptsResponse

    @POST("api/groups/{id}/prompts/")
    suspend fun createPrompt(
        @Path("id") groupId: Int,
        @Body body: TextBody
    ): Prompt

    @Multipart
    @POST("api/prompts/{id}/answers/")
    suspend fun answerPrompt(
        @Path("id") promptId: Int,
        @Part photo: MultipartBody.Part?,
        @Part audio: MultipartBody.Part?
    ): Answer

    @GET("api/groups/{id}/episodes/")
    suspend fun getEpisodes(@Path("id") groupId: Int): EpisodesResponse
}
