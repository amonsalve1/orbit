package com.appdev.app.util

import org.json.JSONObject
import retrofit2.HttpException
import java.io.IOException

fun Throwable.userMessage(): String {
    return when (this) {
        is HttpException -> {
            val body = response()?.errorBody()?.string()
            body?.let { runCatching { JSONObject(it).getString("error") }.getOrNull() }
                ?: message()
        }

        is IOException -> "couldn't reach the server"
        else -> message ?: "something went wrong"
    }
}
