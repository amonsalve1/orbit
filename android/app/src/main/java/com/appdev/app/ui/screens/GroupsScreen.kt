package com.appdev.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.blur
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import coil3.compose.AsyncImage
import com.appdev.app.data.model.Answer
import com.appdev.app.data.model.Episode
import com.appdev.app.data.model.Group
import com.appdev.app.ui.components.AnswerSheet
import com.appdev.app.ui.components.AnswerViewer
import com.appdev.app.ui.components.AudioRow
import com.appdev.app.ui.components.Chip
import com.appdev.app.ui.components.ErrorStateView
import com.appdev.app.ui.components.GlassCard
import com.appdev.app.ui.components.LoadingView
import com.appdev.app.ui.components.OrbitSheet
import com.appdev.app.ui.components.OrbitTextField
import com.appdev.app.ui.components.PrimaryButton
import com.appdev.app.ui.components.ScreenTitle
import com.appdev.app.ui.components.SecondaryButton
import com.appdev.app.ui.components.SectionLabel
import com.appdev.app.ui.components.Toast
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.util.mediaUrl
import com.appdev.app.util.shortDate
import com.appdev.app.viewmodel.GroupsSheet
import com.appdev.app.viewmodel.GroupsUiState
import com.appdev.app.viewmodel.GroupsViewModel

@Composable
fun GroupsScreen(
    groupsViewModel: GroupsViewModel = hiltViewModel()
) {
    val uiState by groupsViewModel.uiState.collectAsStateWithLifecycle()
    val prompt = uiState.current
    val group = uiState.selected

    GroupsScreenContent(
        uiState = uiState,
        onRetry = groupsViewModel::load,
        onSelect = groupsViewModel::select,
        onAnswer = { groupsViewModel.showSheet(GroupsSheet.Answer) },
        onNew = { groupsViewModel.showSheet(GroupsSheet.New) },
        onDraftChange = groupsViewModel::setDraft,
        onSetPrompt = groupsViewModel::setPrompt,
        onArchive = groupsViewModel::showArchive,
        onOpenAnswer = { groupsViewModel.showSheet(GroupsSheet.Viewer(it)) }
    )

    val viewer = uiState.sheet as? GroupsSheet.Viewer
    if (viewer != null && prompt != null) {
        AnswerViewer(prompt = prompt, start = viewer.index, onDismiss = { groupsViewModel.showSheet(null) })
    }

    if (uiState.sheet == GroupsSheet.New) {
        OrbitSheet(onDismiss = { groupsViewModel.showSheet(null) }) {
            SectionLabel("new group")
            OrbitTextField(
                value = uiState.newName,
                onValueChange = groupsViewModel::setNewName,
                placeholder = "home crew, swim team...",
                modifier = Modifier.padding(top = Padding.small)
            )
            SectionLabel("friends to add", modifier = Modifier.padding(top = Padding.large))
            OrbitTextField(
                value = uiState.newMember,
                onValueChange = groupsViewModel::setNewMember,
                placeholder = "@maya, @kai",
                modifier = Modifier.padding(top = Padding.small)
            )
            PrimaryButton(
                text = "create group",
                onClick = groupsViewModel::createGroup,
                enabled = uiState.newName.isNotBlank(),
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = Padding.section)
            )
        }
    }

    Box(modifier = Modifier.fillMaxSize().statusBarsPadding()) {
        Toast(
            message = uiState.toast,
            onDone = groupsViewModel::clearToast,
            modifier = Modifier
                .align(Alignment.TopCenter)
                .padding(top = Padding.small)
        )
    }

    if (uiState.sheet == GroupsSheet.Answer && prompt != null && group != null) {
        AnswerSheet(
            prompt = prompt,
            groupName = group.name,
            onDismiss = { groupsViewModel.showSheet(null) },
            onAnswered = groupsViewModel::onAnswered
        )
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun GroupsScreenContent(
    uiState: GroupsUiState,
    onRetry: () -> Unit,
    onSelect: (Group) -> Unit,
    onAnswer: () -> Unit,
    onNew: () -> Unit,
    onDraftChange: (String) -> Unit,
    onSetPrompt: () -> Unit,
    onArchive: (Boolean) -> Unit,
    onOpenAnswer: (Int) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
            .padding(horizontal = Padding.screen)
    ) {
        ScreenTitle("groups")

        when {
            uiState.groups?.isEmpty() == true -> Column(
                modifier = Modifier.fillMaxSize(),
                verticalArrangement = Arrangement.Center,
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                Text(text = "no groups yet", style = MaterialTheme.typography.bodyLarge, color = TextMuted)
                PrimaryButton(text = "start a group", onClick = onNew, modifier = Modifier.padding(top = Padding.large))
            }
            uiState.groups != null -> Column(
                modifier = Modifier
                    .verticalScroll(rememberScrollState())
                    .navigationBarsPadding()
                    .padding(bottom = Padding.navClearance)
            ) {
                FlowRow(horizontalArrangement = Arrangement.spacedBy(Padding.small), verticalArrangement = Arrangement.spacedBy(Padding.small)) {
                    uiState.groups.forEach { group ->
                        Chip(text = group.name, selected = group.id == uiState.selectedId, onClick = { onSelect(group) })
                    }
                    Chip(text = "new", selected = false, onClick = onNew)
                }

                GlassCard(modifier = Modifier.padding(top = Padding.medium)) {
                    val current = uiState.current
                    if (current == null) {
                        SectionLabel("this week's prompt")
                        OrbitTextField(
                            value = uiState.draft,
                            onValueChange = onDraftChange,
                            placeholder = "show your desk during finals",
                            modifier = Modifier.padding(vertical = Padding.medium)
                        )
                        SecondaryButton(
                            text = "set prompt",
                            onClick = onSetPrompt,
                            enabled = uiState.draft.isNotBlank(),
                            modifier = Modifier.fillMaxWidth()
                        )
                    } else {
                        Text(
                            text = current.text,
                            style = MaterialTheme.typography.titleLarge,
                            modifier = Modifier.padding(bottom = Padding.section)
                        )
                        if (!uiState.answered) {
                            SecondaryButton(text = "answer", onClick = onAnswer, modifier = Modifier.fillMaxWidth())
                        }
                    }
                }

                Row(
                    modifier = Modifier.padding(top = Padding.section),
                    horizontalArrangement = Arrangement.spacedBy(Padding.section)
                ) {
                    UnderlineTab(text = "responses", selected = !uiState.archive, onClick = { onArchive(false) })
                    UnderlineTab(text = "archive", selected = uiState.archive, onClick = { onArchive(true) })
                }

                if (uiState.archive) {
                    Archive(episodes = uiState.episodes)
                } else uiState.current?.let { prompt ->
                    if (!uiState.answered && prompt.answers.isNotEmpty()) {
                        GlassCard(modifier = Modifier.padding(top = Padding.section)) {
                            Text(
                                text = "answer to see others' responses",
                                style = MaterialTheme.typography.bodyMedium,
                                color = TextMuted,
                                textAlign = TextAlign.Center,
                                modifier = Modifier.fillMaxWidth()
                            )
                        }
                    }
                    Responses(answers = prompt.answers, hidden = !uiState.answered, onOpen = onOpenAnswer)
                }
            }

            uiState.error != null -> ErrorStateView(message = uiState.error, onRetry = onRetry)
            else -> LoadingView()
        }
    }
}

@Composable
private fun UnderlineTab(text: String, selected: Boolean, onClick: () -> Unit) {
    Column(modifier = Modifier.clickable(onClick = onClick)) {
        Text(
            text = text,
            style = MaterialTheme.typography.titleMedium,
            color = if (selected) TextMain else TextMuted
        )
        Box(
            modifier = Modifier
                .padding(top = 6.dp)
                .height(2.dp)
                .fillMaxWidth()
                .background(if (selected) TextMain else Color.Transparent)
        )
    }
}

@Composable
private fun Archive(episodes: List<Episode>) {
    Column(
        modifier = Modifier.padding(top = Padding.medium),
        verticalArrangement = Arrangement.spacedBy(Padding.medium)
    ) {
        if (episodes.isEmpty()) {
            Text(text = "past weeks show up here", style = MaterialTheme.typography.bodyLarge, color = TextMuted)
        }
        episodes.forEach { episode ->
            GlassCard {
                SectionLabel("week of ${shortDate(episode.weekStart)}")
                Text(
                    text = episode.text,
                    style = MaterialTheme.typography.titleMedium,
                    modifier = Modifier.padding(top = 4.dp, bottom = Padding.medium)
                )
                val recap = episode.audioUrl
                if (recap != null) {
                    AudioRow(url = recap, label = "recap")
                } else {
                    episode.clips.forEach { clip ->
                        clip.audioUrl?.let {
                            AudioRow(
                                url = it,
                                label = firstName(clip.user.name).lowercase(),
                                modifier = Modifier.padding(bottom = Padding.small)
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun Responses(answers: List<Answer>, hidden: Boolean, onOpen: (Int) -> Unit) {
    Column(
        modifier = Modifier.padding(top = Padding.medium),
        verticalArrangement = Arrangement.spacedBy(Padding.medium)
    ) {
        answers.withIndex().chunked(3).forEach { row ->
            Row(horizontalArrangement = Arrangement.spacedBy(Padding.medium)) {
                row.forEach { (index, answer) ->
                    Column(
                        modifier = Modifier
                            .weight(1f)
                            .clickable(enabled = !hidden) { onOpen(index) },
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        AsyncImage(
                            model = mediaUrl(answer.photoUrl),
                            contentDescription = null,
                            contentScale = ContentScale.Crop,
                            modifier = Modifier
                                .fillMaxWidth()
                                .aspectRatio(1f)
                                .clip(RoundedCornerShape(14.dp))
                                .then(if (hidden) Modifier.blur(18.dp) else Modifier)
                        )
                        Text(
                            text = if (hidden) "hidden" else firstName(answer.user.name).lowercase(),
                            style = MaterialTheme.typography.bodyMedium,
                            color = TextMuted,
                            modifier = Modifier.padding(top = 6.dp)
                        )
                    }
                }
                repeat(3 - row.size) { Column(modifier = Modifier.weight(1f)) {} }
            }
        }
    }
}

@Preview
@Composable
private fun GroupsScreenPreview() {
    OrbitTheme {
        GroupsScreenContent(
            uiState = GroupsUiState(groups = listOf(Group(1, "home crew"), Group(2, "swim team")), selectedId = 1),
            onRetry = {},
            onSelect = {},
            onAnswer = {},
            onNew = {},
            onDraftChange = {},
            onSetPrompt = {},
            onArchive = {},
            onOpenAnswer = {}
        )
    }
}
