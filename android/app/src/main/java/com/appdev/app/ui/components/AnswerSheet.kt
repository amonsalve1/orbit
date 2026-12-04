package com.appdev.app.ui.components

import android.Manifest
import android.content.pm.PackageManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import coil3.compose.AsyncImage
import com.appdev.app.data.model.Prompt
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.InputFill
import com.appdev.app.ui.theme.Line
import com.appdev.app.ui.theme.Mint
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.VoiceRecorder
import com.appdev.app.viewmodel.AnswerViewModel

@Composable
fun AnswerSheet(
    prompt: Prompt,
    groupName: String,
    onDismiss: () -> Unit,
    onAnswered: () -> Unit,
    answerViewModel: AnswerViewModel = hiltViewModel(key = "answer-${prompt.id}")
) {
    val uiState by answerViewModel.uiState.collectAsStateWithLifecycle()
    val context = LocalContext.current
    val recorder = remember { VoiceRecorder(context) }

    DisposableEffect(Unit) {
        onDispose { if (uiState.recording) recorder.stop() }
    }

    val pickPhoto = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        uri?.let(answerViewModel::setPhoto)
    }
    fun startRecording() {
        runCatching { recorder.start() }.onSuccess { answerViewModel.setRecording(true) }
    }
    val askMic = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
        if (granted) startRecording()
    }

    OrbitSheet(onDismiss = onDismiss) {
        Text(
            text = prompt.text,
            style = MaterialTheme.typography.titleLarge,
            textAlign = TextAlign.Center,
            modifier = Modifier
                .fillMaxWidth()
                .padding(bottom = Padding.section)
        )

        val shape = RoundedCornerShape(18.dp)
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(200.dp)
                .clip(shape)
                .background(InputFill)
                .border(1.dp, Line, shape)
                .clickable {
                    pickPhoto.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                },
            contentAlignment = Alignment.Center
        ) {
            if (uiState.photo == null) {
                Text(text = "+ tap to add a photo", style = MaterialTheme.typography.bodyLarge, color = TextMuted)
            } else {
                AsyncImage(
                    model = uiState.photo,
                    contentDescription = null,
                    contentScale = ContentScale.Crop,
                    modifier = Modifier.fillMaxWidth()
                )
            }
        }

        SecondaryButton(
            text = when {
                uiState.recording -> "recording, tap to stop"
                uiState.audio != null -> "voice memo added, tap to redo"
                else -> "+ tap to record a voice memo"
            },
            onClick = {
                if (uiState.recording) {
                    answerViewModel.setRecording(false, recorder.stop())
                } else if (ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
                    startRecording()
                } else {
                    askMic.launch(Manifest.permission.RECORD_AUDIO)
                }
            },
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = Padding.medium)
                .then(if (uiState.recording) Modifier.border(1.dp, Mint, RoundedCornerShape(22.dp)) else Modifier)
        )

        uiState.error?.let {
            Text(text = it, style = MaterialTheme.typography.bodyMedium, color = ErrorRed, modifier = Modifier.padding(top = Padding.small))
        }

        PrimaryButton(
            text = "send to $groupName",
            onClick = { answerViewModel.submit(prompt.id, onAnswered) },
            enabled = uiState.canSubmit,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = Padding.section)
        )
    }
}
