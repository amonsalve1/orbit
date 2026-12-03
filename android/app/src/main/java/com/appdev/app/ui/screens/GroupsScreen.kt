package com.appdev.app.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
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
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import coil3.compose.AsyncImage
import com.appdev.app.data.model.Answer
import com.appdev.app.data.model.Group
import com.appdev.app.ui.components.AnswerSheet
import com.appdev.app.ui.components.Chip
import com.appdev.app.ui.components.EmptyStateView
import com.appdev.app.ui.components.ErrorStateView
import com.appdev.app.ui.components.GlassCard
import com.appdev.app.ui.components.LoadingView
import com.appdev.app.ui.components.ScreenTitle
import com.appdev.app.ui.components.SecondaryButton
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.util.mediaUrl
import com.appdev.app.viewmodel.GroupsSheet
import com.appdev.app.viewmodel.GroupsUiState
import com.appdev.app.viewmodel.GroupsViewModel

@Composable
fun GroupsScreen(
    groupsViewModel: GroupsViewModel = hiltViewModel()
) {
    val uiState by groupsViewModel.uiState.collectAsStateWithLifecycle()

    GroupsScreenContent(
        uiState = uiState,
        onRetry = groupsViewModel::load,
        onSelect = groupsViewModel::select,
        onAnswer = { groupsViewModel.showSheet(GroupsSheet.Answer) }
    )

    val prompt = uiState.current
    val group = uiState.selected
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
    onAnswer: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
            .padding(horizontal = Padding.screen)
    ) {
        ScreenTitle("groups")

        when {
            uiState.groups?.isEmpty() == true -> EmptyStateView(message = "no groups yet")
            uiState.groups != null -> Column(
                modifier = Modifier
                    .verticalScroll(rememberScrollState())
                    .padding(bottom = Padding.navClearance)
            ) {
                FlowRow(horizontalArrangement = Arrangement.spacedBy(Padding.small), verticalArrangement = Arrangement.spacedBy(Padding.small)) {
                    uiState.groups.forEach { group ->
                        Chip(text = group.name, selected = group.id == uiState.selectedId, onClick = { onSelect(group) })
                    }
                }

                GlassCard(modifier = Modifier.padding(top = Padding.medium)) {
                    Text(
                        text = uiState.current?.text ?: "no prompt this week yet",
                        style = MaterialTheme.typography.titleLarge,
                        modifier = Modifier.padding(bottom = Padding.section)
                    )
                    if (uiState.current != null && !uiState.answered) {
                        SecondaryButton(text = "answer", onClick = onAnswer, modifier = Modifier.fillMaxWidth())
                    }
                }

                uiState.current?.let { prompt ->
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
                    Responses(answers = prompt.answers, hidden = !uiState.answered)
                }
            }

            uiState.error != null -> ErrorStateView(message = uiState.error, onRetry = onRetry)
            else -> LoadingView()
        }
    }
}

@Composable
private fun Responses(answers: List<Answer>, hidden: Boolean) {
    Column(
        modifier = Modifier.padding(top = Padding.medium),
        verticalArrangement = Arrangement.spacedBy(Padding.medium)
    ) {
        answers.chunked(3).forEach { row ->
            Row(horizontalArrangement = Arrangement.spacedBy(Padding.medium)) {
                row.forEach { answer ->
                    Column(modifier = Modifier.weight(1f), horizontalAlignment = Alignment.CenterHorizontally) {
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
            onAnswer = {}
        )
    }
}
