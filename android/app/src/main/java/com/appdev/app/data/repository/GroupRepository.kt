package com.appdev.app.data.repository

import android.content.Context
import android.net.Uri
import com.appdev.app.data.model.Answer
import com.appdev.app.data.model.Episode
import com.appdev.app.data.model.FriendRequestBody
import com.appdev.app.data.model.Group
import com.appdev.app.data.model.GroupBody
import com.appdev.app.data.model.Prompt
import com.appdev.app.data.model.TextBody
import com.appdev.app.data.remote.OrbitApiService
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.MultipartBody
import okhttp3.RequestBody.Companion.asRequestBody
import java.io.File
import java.time.ZoneId
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class GroupRepository @Inject constructor(
    @ApplicationContext private val context: Context,
    private val api: OrbitApiService
) {
    suspend fun getGroups(): Result<List<Group>> = runCatching {
        api.getGroups().groups
    }

    suspend fun createGroup(name: String): Result<Group> = runCatching {
        api.createGroup(GroupBody(name, ZoneId.systemDefault().id))
    }

    suspend fun addMember(groupId: Int, username: String): Result<Group> = runCatching {
        api.addMember(groupId, FriendRequestBody(username))
    }

    suspend fun getPrompts(groupId: Int): Result<List<Prompt>> = runCatching {
        api.getPrompts(groupId).prompts
    }

    suspend fun createPrompt(groupId: Int, text: String): Result<Prompt> = runCatching {
        api.createPrompt(groupId, TextBody(text))
    }

    suspend fun answer(promptId: Int, photo: Uri?, audio: File?): Result<Answer> = runCatching {
        val photoPart = photo?.let { withContext(Dispatchers.IO) { imagePart(context, it, "photo") } }
        val audioPart = audio?.let {
            MultipartBody.Part.createFormData("audio", it.name, it.asRequestBody("audio/mp4".toMediaType()))
        }
        api.answerPrompt(promptId, photoPart, audioPart)
    }

    suspend fun getEpisodes(groupId: Int): Result<List<Episode>> = runCatching {
        api.getEpisodes(groupId).episodes
    }
}
