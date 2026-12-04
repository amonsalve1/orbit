package com.appdev.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.outlined.ArrowBackIos
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.FriendPage
import com.appdev.app.data.model.ShelfItem
import com.appdev.app.data.model.UserSummary
import com.appdev.app.ui.components.ActionRow
import com.appdev.app.ui.components.BigPlanet
import com.appdev.app.ui.components.CardDivider
import com.appdev.app.ui.components.ErrorStateView
import com.appdev.app.ui.components.GlassCard
import com.appdev.app.ui.components.IconCircleButton
import com.appdev.app.ui.components.LoadingView
import com.appdev.app.ui.components.LogSheet
import com.appdev.app.ui.components.MoonRow
import com.appdev.app.ui.components.PlanSheet
import com.appdev.app.ui.components.QuestionSheet
import com.appdev.app.ui.components.ReplySheet
import com.appdev.app.ui.components.SearchSheet
import com.appdev.app.ui.components.SecondaryButton
import com.appdev.app.ui.components.SectionLabel
import com.appdev.app.ui.theme.Mint
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.mediaUrl
import com.appdev.app.viewmodel.FriendPageUiState
import com.appdev.app.viewmodel.FriendSheet
import com.appdev.app.viewmodel.SearchTarget
import com.appdev.app.viewmodel.FriendPageViewModel

@Composable
fun FriendPageScreen(
    onBack: () -> Unit,
    friendPageViewModel: FriendPageViewModel = hiltViewModel()
) {
    val uiState by friendPageViewModel.uiState.collectAsStateWithLifecycle()

    FriendPageContent(
        uiState = uiState,
        onBack = onBack,
        onRetry = friendPageViewModel::load,
        onFlip = friendPageViewModel::flip,
        onSend = { friendPageViewModel.showSheet(FriendSheet.Send) },
        onLog = { friendPageViewModel.showSheet(FriendSheet.Log) },
        onPlan = { friendPageViewModel.showSheet(FriendSheet.Plan) },
        onToggleMoons = friendPageViewModel::toggleMoons,
        onShelfItem = { friendPageViewModel.showSheet(FriendSheet.Reply(it)) },
        onQuestion = { friendPageViewModel.showSheet(FriendSheet.Question) }
    )

    val page = uiState.page ?: return
    when (val sheet = uiState.sheet) {
        is FriendSheet.Reply -> ReplySheet(
            shelfItem = sheet.shelfItem,
            name = uiState.firstName,
            onDismiss = { friendPageViewModel.showSheet(null) },
            onSent = friendPageViewModel::onSheetDone
        )

        FriendSheet.Plan -> page.overlap?.let { overlap ->
            PlanSheet(
                friend = UserSummary(page.id, page.name, "", page.avatarUrl),
                start = overlap.start,
                end = overlap.end,
                onDismiss = { friendPageViewModel.showSheet(null) },
                onPlanned = friendPageViewModel::onSheetDone
            )
        }

        FriendSheet.Log -> LogSheet(
            friendId = page.id,
            name = uiState.firstName,
            onDismiss = { friendPageViewModel.showSheet(null) },
            onLogged = friendPageViewModel::onSheetDone
        )

        FriendSheet.Send -> SearchSheet(
            title = "send ${uiState.firstName.lowercase()} a capsule",
            target = SearchTarget.Send(page.id, uiState.firstName),
            onDismiss = { friendPageViewModel.showSheet(null) },
            onDone = friendPageViewModel::onSheetDone
        )

        FriendSheet.Question -> page.question?.let { question ->
            QuestionSheet(
                question = question,
                name = uiState.firstName,
                onDismiss = { friendPageViewModel.showSheet(null) },
                onAnswered = friendPageViewModel::onSheetDone
            )
        }

        null -> Unit
    }
}

@Composable
private fun FriendPageContent(
    uiState: FriendPageUiState,
    onBack: () -> Unit,
    onRetry: () -> Unit,
    onFlip: () -> Unit,
    onSend: () -> Unit,
    onLog: () -> Unit,
    onPlan: () -> Unit,
    onToggleMoons: () -> Unit,
    onShelfItem: (ShelfItem) -> Unit,
    onQuestion: () -> Unit
) {
    Box(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
    ) {
        when {
            uiState.page != null -> PageBody(uiState, uiState.page, onFlip, onSend, onLog, onPlan, onToggleMoons, onShelfItem, onQuestion)
            uiState.error != null -> ErrorStateView(message = uiState.error, onRetry = onRetry)
            else -> LoadingView()
        }

        IconCircleButton(
            icon = Icons.AutoMirrored.Outlined.ArrowBackIos,
            contentDescription = "back",
            onClick = onBack,
            modifier = Modifier.padding(Padding.screen)
        )
    }
}

@Composable
private fun PageBody(
    uiState: FriendPageUiState,
    page: FriendPage,
    onFlip: () -> Unit,
    onSend: () -> Unit,
    onLog: () -> Unit,
    onPlan: () -> Unit,
    onToggleMoons: () -> Unit,
    onShelfItem: (ShelfItem) -> Unit,
    onQuestion: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = Padding.screen)
            .padding(bottom = Padding.section),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        BigPlanet(
            mood = uiState.mood,
            photoUrl = mediaUrl(page.avatarUrl),
            flipped = uiState.flipped,
            onClick = onFlip
        )

        Text(
            text = page.name,
            style = MaterialTheme.typography.headlineMedium,
            textAlign = TextAlign.Center
        )
        Text(
            text = uiState.detailText,
            style = MaterialTheme.typography.bodyLarge,
            color = TextMuted,
            textAlign = TextAlign.Center,
            modifier = Modifier.padding(top = 6.dp)
        )
        if (page.hereNow) {
            Row(
                modifier = Modifier.padding(top = Padding.small),
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(8.dp)
                        .clip(CircleShape)
                        .background(Mint)
                )
                SectionLabel("online now", color = Mint)
            }
        }

        GlassCard(modifier = Modifier.padding(top = Padding.section)) {
            ActionRow(label = "send a capsule", value = uiState.sendText, action = "send", onAction = onSend, primary = true)
            CardDivider()
            ActionRow(label = "last contact", value = uiState.contactText, action = "log", onAction = onLog)
            CardDivider()
            ActionRow(label = "both home", value = uiState.homeText, action = "plan", onAction = onPlan)
        }

        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = Padding.section, bottom = Padding.large),
            verticalAlignment = Alignment.CenterVertically
        ) {
            SectionLabel("you both", modifier = Modifier.weight(1f))
            SecondaryButton(text = "shared moons", onClick = onToggleMoons)
        }

        if (uiState.youBoth.isEmpty()) {
            Text(
                text = "nothing in common on your shelves yet",
                style = MaterialTheme.typography.bodyMedium,
                color = TextMuted,
                modifier = Modifier.fillMaxWidth()
            )
        } else {
            MoonRow(items = uiState.youBoth, onClick = onShelfItem)
        }

        if (uiState.showMoons) {
            GlassCard(modifier = Modifier.padding(top = Padding.large)) {
                page.moons.forEachIndexed { index, moon ->
                    if (index > 0) CardDivider()
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        SectionLabel(moon.kind, modifier = Modifier.width(72.dp))
                        Text(
                            text = moon.title,
                            style = MaterialTheme.typography.bodyLarge,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            modifier = Modifier.weight(1f)
                        )
                    }
                }
                if (page.moons.isEmpty()) {
                    Text(text = "no shared moons yet", style = MaterialTheme.typography.bodyMedium, color = TextMuted)
                }
            }
        }

        page.question?.let { question ->
            GlassCard(
                modifier = Modifier
                    .padding(top = Padding.section)
                    .clickable(onClick = onQuestion)
            ) {
                SectionLabel("pair question")
                Text(
                    text = uiState.questionText,
                    style = MaterialTheme.typography.titleMedium,
                    modifier = Modifier.padding(top = 4.dp)
                )
                question.theirs?.let {
                    Text(
                        text = "${uiState.firstName.lowercase()}: $it",
                        style = MaterialTheme.typography.bodyLarge,
                        color = TextMuted,
                        modifier = Modifier.padding(top = Padding.small)
                    )
                }
            }
        }
    }
}

@Preview
@Composable
private fun FriendPagePreview() {
    OrbitTheme {
        FriendPageContent(
            uiState = FriendPageUiState(
                page = FriendPage(
                    id = 2,
                    name = "Kai Park",
                    city = "New York NY",
                    timezone = "America/New_York",
                    mood = "swamped",
                    hereNow = true
                )
            ),
            onBack = {},
            onRetry = {},
            onFlip = {},
            onSend = {},
            onLog = {},
            onPlan = {},
            onToggleMoons = {},
            onShelfItem = {},
            onQuestion = {}
        )
    }
}
