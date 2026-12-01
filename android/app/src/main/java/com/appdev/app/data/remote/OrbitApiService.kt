package com.appdev.app.data.remote

import com.appdev.app.data.model.AnswerBody
import com.appdev.app.data.model.CheckInBody
import com.appdev.app.data.model.CheckInResult
import com.appdev.app.data.model.FeedResponse
import com.appdev.app.data.model.FriendPage
import com.appdev.app.data.model.FriendRequestBody
import com.appdev.app.data.model.Friendship
import com.appdev.app.data.model.FriendsResponse
import com.appdev.app.data.model.LoginBody
import com.appdev.app.data.model.OrbitResponse
import com.appdev.app.data.model.Question
import com.appdev.app.data.model.RegisterBody
import com.appdev.app.data.model.Session
import com.appdev.app.data.model.TextBody
import retrofit2.http.Body
import retrofit2.http.DELETE
import retrofit2.http.GET
import retrofit2.http.POST
import retrofit2.http.Path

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
}
