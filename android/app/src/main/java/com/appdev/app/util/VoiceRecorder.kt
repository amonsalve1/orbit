package com.appdev.app.util

import android.content.Context
import android.media.MediaRecorder
import android.os.Build
import java.io.File

class VoiceRecorder(private val context: Context) {
    private var recorder: MediaRecorder? = null
    var file: File? = null
        private set

    fun start() {
        val out = File(context.cacheDir, "memo-${System.currentTimeMillis()}.m4a")
        @Suppress("DEPRECATION")
        val created = if (Build.VERSION.SDK_INT >= 31) MediaRecorder(context) else MediaRecorder()
        recorder = created.apply {
            setAudioSource(MediaRecorder.AudioSource.MIC)
            setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            setOutputFile(out.absolutePath)
            prepare()
            start()
        }
        file = out
    }

    fun stop(): File? {
        runCatching { recorder?.stop() }
        recorder?.release()
        recorder = null
        return file
    }
}
