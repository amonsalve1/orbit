package com.appdev.app.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.HomeDate
import com.appdev.app.data.model.OverlapEntry
import com.appdev.app.data.model.Plan
import com.appdev.app.data.model.UserSummary
import com.appdev.app.ui.components.Avatar
import com.appdev.app.ui.components.Chip
import com.appdev.app.ui.components.ErrorStateView
import com.appdev.app.ui.components.GlassCard
import com.appdev.app.ui.components.HomeArc
import com.appdev.app.ui.components.HomeDatesSheet
import com.appdev.app.ui.components.LoadingView
import com.appdev.app.ui.components.PlanSheet
import com.appdev.app.ui.components.PrimaryButton
import com.appdev.app.ui.components.ScreenTitle
import com.appdev.app.ui.components.SecondaryButton
import com.appdev.app.ui.components.SectionLabel
import com.appdev.app.ui.components.Timeline
import com.appdev.app.ui.theme.JetBrainsMono
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Sizes
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.util.firstName
import com.appdev.app.util.shortDate
import com.appdev.app.viewmodel.PlansSheet
import com.appdev.app.viewmodel.PlansUiState
import com.appdev.app.viewmodel.PlansViewModel

@Composable
fun PlansScreen(
    plansViewModel: PlansViewModel = hiltViewModel()
) {
    val uiState by plansViewModel.uiState.collectAsStateWithLifecycle()

    PlansScreenContent(
        uiState = uiState,
        onRetry = plansViewModel::load,
        onEditDates = { plansViewModel.showSheet(PlansSheet.Dates) },
        onPlan = { plansViewModel.showSheet(PlansSheet.Plan(it)) },
        onCancel = plansViewModel::cancel,
        onFilter = plansViewModel::setFilter
    )

    when (val sheet = uiState.sheet) {
        is PlansSheet.Plan -> PlanSheet(
            friend = sheet.overlap.friend,
            start = sheet.overlap.startDate,
            end = sheet.overlap.endDate,
            onDismiss = { plansViewModel.showSheet(null) },
            onPlanned = plansViewModel::onSheetDone
        )

        PlansSheet.Dates -> HomeDatesSheet(
            existing = uiState.home,
            onDismiss = { plansViewModel.showSheet(null) },
            onSaved = plansViewModel::onSheetDone
        )

        null -> Unit
    }
}

@Composable
private fun PlansScreenContent(
    uiState: PlansUiState,
    onRetry: () -> Unit,
    onEditDates: () -> Unit,
    onPlan: (OverlapEntry) -> Unit,
    onCancel: (Plan) -> Unit,
    onFilter: (Int?) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .statusBarsPadding()
            .padding(horizontal = Padding.screen)
    ) {
        ScreenTitle("plans")

        when {
            uiState.homeDates != null -> Column(
                modifier = Modifier
                    .verticalScroll(rememberScrollState())
                    .navigationBarsPadding()
                    .padding(bottom = Padding.navClearance)
            ) {
                HomeCard(uiState, onEditDates)

                uiState.home?.let { home ->
                    SectionLabel("launch windows", modifier = Modifier.padding(top = Padding.section, bottom = Padding.medium))
                    if (uiState.groups.isNotEmpty()) {
                        LazyRow(
                            horizontalArrangement = Arrangement.spacedBy(Padding.small),
                            modifier = Modifier.padding(bottom = Padding.medium)
                        ) {
                            item { Chip(text = "all", selected = uiState.filter == null, onClick = { onFilter(null) }) }
                            items(uiState.groups, key = { it.id }) { group ->
                                Chip(text = group.name, selected = uiState.filter == group.id, onClick = { onFilter(group.id) })
                            }
                        }
                    }
                    Timeline(home = home, overlaps = uiState.visibleOverlaps)
                }

                SectionLabel("you overlap with", modifier = Modifier.padding(top = Padding.section, bottom = Padding.medium))
                if (uiState.visibleOverlaps.isEmpty()) {
                    Text(
                        text = if (uiState.home == null) "add your dates to see who's home with you" else "no one overlaps with you yet",
                        style = MaterialTheme.typography.bodyLarge,
                        color = TextMuted
                    )
                }
                uiState.visibleOverlaps.forEach { overlap ->
                    OverlapRow(
                        overlap = overlap,
                        plan = uiState.planWith(overlap.friend.id),
                        onPlan = { onPlan(overlap) },
                        onCancel = onCancel
                    )
                }
            }

            uiState.error != null -> ErrorStateView(message = uiState.error, onRetry = onRetry)
            else -> LoadingView()
        }
    }
}

@Composable
private fun HomeCard(uiState: PlansUiState, onEditDates: () -> Unit) {
    val home = uiState.home
    val days = uiState.daysUntilHome

    GlassCard {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(modifier = Modifier.weight(1f)) {
                SectionLabel(if (days != null && days <= 0) "you're" else "home in")
                Text(
                    text = when {
                        home == null -> "add dates"
                        days != null && days <= 0 -> "home"
                        else -> "$days days"
                    },
                    style = TextStyle(fontFamily = JetBrainsMono, fontWeight = FontWeight.Medium, fontSize = 44.sp)
                )
            }
            SecondaryButton(text = "edit dates", onClick = onEditDates)
        }

        if (home != null) {
            HomeArc(
                progress = 1f - ((days ?: 0).toFloat() / 30f),
                modifier = Modifier.padding(top = Padding.medium)
            )
            Text(
                text = "home ${shortDate(home.startDate)} to ${shortDate(home.endDate)}",
                style = MaterialTheme.typography.bodyLarge,
                color = TextMuted,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = Padding.small),
                textAlign = TextAlign.Center
            )
        }
    }
}

@Composable
private fun OverlapRow(
    overlap: OverlapEntry,
    plan: Plan?,
    onPlan: () -> Unit,
    onCancel: (Plan) -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = Padding.small),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Padding.medium)
    ) {
        Avatar(user = overlap.friend, size = Sizes.avatar)
        Column(modifier = Modifier.weight(1f)) {
            Text(text = "${firstName(overlap.friend.name)}, ${overlap.days} days", style = MaterialTheme.typography.titleMedium)
            Text(
                text = plan?.let { p -> listOfNotNull(p.title, p.date?.let(::shortDate)).joinToString(", ") }
                    ?: "${shortDate(overlap.startDate)} to ${shortDate(overlap.endDate)}",
                style = MaterialTheme.typography.bodyMedium,
                color = TextMuted
            )
        }
        if (plan == null) {
            PrimaryButton(text = "plan", onClick = onPlan)
        } else {
            SecondaryButton(text = "cancel", onClick = { onCancel(plan) })
        }
    }
}

@Preview
@Composable
private fun PlansScreenPreview() {
    OrbitTheme {
        PlansScreenContent(
            uiState = PlansUiState(
                homeDates = listOf(HomeDate(1, 1, "2026-12-18", "2027-01-10")),
                overlaps = listOf(
                    OverlapEntry(UserSummary(2, "Maya Ong", "maya"), "2026-12-27", "2027-01-08", 12)
                )
            ),
            onRetry = {},
            onEditDates = {},
            onPlan = {},
            onCancel = {},
            onFilter = {}
        )
    }
}
