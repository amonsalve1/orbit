package com.appdev.app.data.repository

import android.content.Context
import android.net.Uri
import com.appdev.app.data.model.MoodBody
import com.appdev.app.data.model.User
import com.appdev.app.data.remote.OrbitApiService
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaTypeOrNull
import okhttp3.MultipartBody
import okhttp3.RequestBody.Companion.toRequestBody
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class ProfileRepository @Inject constructor(
    @ApplicationContext private val context: Context,
    private val api: OrbitApiService,
    private val sessionStore: SessionStore
) {
    suspend fun refreshMe(): Result<User> = runCatching {
        api.getMe().also(sessionStore::updateUser)
    }

    suspend fun setMood(mood: String): Result<User> = runCatching {
        api.setMood(MoodBody(mood)).also(sessionStore::updateUser)
    }

    suspend fun uploadPhoto(uri: Uri): Result<User> = runCatching {
        val part = withContext(Dispatchers.IO) { imagePart(context, uri, "photo") }
        api.uploadPhoto(part).also(sessionStore::updateUser)
    }
}

fun imagePart(context: Context, uri: Uri, name: String): MultipartBody.Part {
    val resolver = context.contentResolver
    val type = resolver.getType(uri) ?: "image/jpeg"
    val ext = if (type.endsWith("png")) "png" else "jpg"
    val bytes = resolver.openInputStream(uri)?.use { it.readBytes() } ?: error("couldn't read that photo")
    return MultipartBody.Part.createFormData(name, "$name.$ext", bytes.toRequestBody(type.toMediaTypeOrNull()))
}
