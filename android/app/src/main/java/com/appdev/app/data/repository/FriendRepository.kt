package com.appdev.app.data.repository

import com.appdev.app.data.model.AnswerBody
import com.appdev.app.data.model.CheckInBody
import com.appdev.app.data.model.CheckInMethod
import com.appdev.app.data.model.CheckInResult
import com.appdev.app.data.model.FriendPage
import com.appdev.app.data.model.FriendRequestBody
import com.appdev.app.data.model.Friendship
import com.appdev.app.data.model.FriendsResponse
import com.appdev.app.data.model.OrbitFriend
import com.appdev.app.data.model.Question
import com.appdev.app.data.model.TextBody
import com.appdev.app.data.remote.OrbitApiService
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class FriendRepository @Inject constructor(
    private val api: OrbitApiService
) {
    suspend fun getOrbit(): Result<List<OrbitFriend>> = runCatching {
        api.getOrbit().friends
    }

    suspend fun getFriends(): Result<FriendsResponse> = runCatching {
        api.getFriends()
    }

    suspend fun sendFriendRequest(username: String): Result<Friendship> = runCatching {
        api.sendFriendRequest(FriendRequestBody(username))
    }

    suspend fun answerFriendRequest(friendshipId: Int, accepted: Boolean): Result<Friendship> = runCatching {
        api.answerFriendRequest(friendshipId, AnswerBody(accepted))
    }

    suspend fun removeFriend(userId: Int): Result<Friendship> = runCatching {
        api.removeFriend(userId)
    }

    suspend fun getFriendPage(userId: Int): Result<FriendPage> = runCatching {
        api.getFriendPage(userId)
    }

    suspend fun checkIn(friendId: Int, how: CheckInMethod): Result<CheckInResult> = runCatching {
        api.checkIn(CheckInBody(friendId, how.value))
    }

    suspend fun answerQuestion(questionId: Int, text: String): Result<Question> = runCatching {
        api.answerQuestion(questionId, TextBody(text))
    }
}
