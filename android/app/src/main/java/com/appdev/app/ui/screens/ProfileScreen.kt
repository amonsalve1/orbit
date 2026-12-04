package com.appdev.app.ui.screens

import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.dropShadow
import androidx.compose.ui.graphics.shadow.Shadow
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.Send
import com.appdev.app.data.model.User
import com.appdev.app.ui.components.AtmosphereRow
import com.appdev.app.ui.components.Avatar
import com.appdev.app.ui.components.CapsuleSheet
import com.appdev.app.ui.components.GlassCard
import com.appdev.app.ui.components.MoodSheet
import com.appdev.app.ui.components.Planet
import com.appdev.app.ui.components.PrimaryButton
import com.appdev.app.ui.components.SearchSheet
import com.appdev.app.ui.components.SecondaryButton
import com.appdev.app.ui.components.SectionLabel
import com.appdev.app.ui.components.Toast
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.viewmodel.ProfileSheet
import com.appdev.app.viewmodel.ProfileUiState
import com.appdev.app.viewmodel.ProfileViewModel
import com.appdev.app.viewmodel.SearchTarget

@Composable
fun ProfileScreen(
    profileViewModel: ProfileViewModel = hiltViewModel()
) {
    val uiState by profileViewModel.uiState.collectAsStateWithLifecycle()
    val pickPhoto = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri ->
        uri?.let(profileViewModel::uploadPhoto)
    }

    ProfileScreenContent(
        uiState = uiState,
        onPhoto = { pickPhoto.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) },
        onOpenCapsule = { profileViewModel.showSheet(ProfileSheet.Capsule(it)) },
        onChangeMood = { profileViewModel.showSheet(ProfileSheet.Mood) },
        onAdd = { profileViewModel.showSheet(ProfileSheet.Add) },
        onLogOut = profileViewModel::logOut
    )

    Box(modifier = Modifier.fillMaxSize().statusBarsPadding()) {
        Toast(
            message = uiState.toast,
            onDone = profileViewModel::clearToast,
            modifier = Modifier
                .align(Alignment.TopCenter)
                .padding(top = Padding.small)
        )
    }

    when (val sheet = uiState.sheet) {
        is ProfileSheet.Capsule -> CapsuleSheet(send = sheet.send, onDismiss = profileViewModel::closeCapsule)

        ProfileSheet.Mood -> MoodSheet(
            current = uiState.mood,
            onDismiss = { profileViewModel.showSheet(null) },
            onSaved = { profileViewModel.showSheet(null) }
        )

        ProfileSheet.Add -> SearchSheet(
            title = "add to your atmosphere",
            target = SearchTarget.Add,
            onDismiss = { profileViewModel.showSheet(null) },
            onDone = profileViewModel::onAdded
        )

        null -> Unit
    }
}

@Composable
private fun ProfileScreenContent(
    uiState: ProfileUiState,
    onPhoto: () -> Unit,
    onOpenCapsule: (Send) -> Unit,
    onChangeMood: () -> Unit,
    onAdd: () -> Unit,
    onLogOut: () -> Unit
) {
    val user = uiState.user ?: return

    Column(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
            .verticalScroll(rememberScrollState())
            .navigationBarsPadding()
            .padding(top = Padding.section, bottom = Padding.navClearance),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Column(
            modifier = Modifier.padding(horizontal = Padding.screen),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            uiState.capsule?.let { send ->
                GlassCard(modifier = Modifier.padding(bottom = Padding.section)) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Column(modifier = Modifier.weight(1f)) {
                            SectionLabel("${firstName(send.sender.name)} sent you a capsule")
                            Text(
                                text = send.item.title,
                                style = MaterialTheme.typography.titleMedium,
                                modifier = Modifier.padding(top = 4.dp)
                            )
                        }
                        PrimaryButton(text = "open", onClick = { onOpenCapsule(send) })
                    }
                }
            }

            Avatar(
                name = user.name,
                url = user.avatarUrl,
                size = 140.dp,
                modifier = Modifier
                    .dropShadow(CircleShape, Shadow(radius = 40.dp, color = uiState.mood.color.copy(alpha = 0.35f)))
                    .border(3.dp, TextMain, CircleShape)
                    .clickable(onClick = onPhoto)
            )

            Text(
                text = user.name,
                style = MaterialTheme.typography.headlineMedium,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(top = Padding.large)
            )
            Text(
                text = uiState.aboutText,
                style = MaterialTheme.typography.bodyLarge,
                color = TextMuted,
                textAlign = TextAlign.Center,
                modifier = Modifier.padding(top = 6.dp)
            )

            SectionLabel(
                "how are you",
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = Padding.section, bottom = Padding.medium)
            )
            GlassCard {
                Row(
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(Padding.large)
                ) {
                    Planet(mood = uiState.mood, size = 52.dp, showFace = true, rim = TextMain)
                    Column(modifier = Modifier.weight(1f)) {
                        Text(text = "feeling ${uiState.mood.label}", style = MaterialTheme.typography.titleMedium)
                        Text(text = "friends see this on your planet", style = MaterialTheme.typography.bodyMedium, color = TextMuted)
                    }
                    SecondaryButton(text = "change", onClick = onChangeMood)
                }
            }

            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = Padding.section),
                verticalAlignment = Alignment.CenterVertically
            ) {
                SectionLabel("your atmosphere, ${uiState.layers.size} layers", modifier = Modifier.weight(1f))
                SecondaryButton(text = "add", onClick = onAdd)
            }
        }

        uiState.layers.forEach { (layer, items) ->
            AtmosphereRow(layer = layer, items = items)
        }

        SecondaryButton(
            text = "log out",
            onClick = onLogOut,
            modifier = Modifier.padding(top = Padding.section)
        )
    }
}

@Preview
@Composable
private fun ProfileScreenPreview() {
    OrbitTheme {
        ProfileScreenContent(
            uiState = ProfileUiState(
                user = User(id = 1, name = "Alex Brown", username = "alex", college = "cornell", mood = "okay"),
                friendCount = 6,
                fadingCount = 2
            ),
            onPhoto = {},
            onOpenCapsule = {},
            onChangeMood = {},
            onAdd = {},
            onLogOut = {}
        )
    }
}
