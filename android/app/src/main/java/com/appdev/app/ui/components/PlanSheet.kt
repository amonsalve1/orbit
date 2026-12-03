package com.appdev.app.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.UserSummary
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Sizes
import com.appdev.app.util.firstName
import com.appdev.app.viewmodel.PlanViewModel
import java.time.LocalDate
import java.time.format.DateTimeFormatter
import java.util.Locale

private val ChipFormatter = DateTimeFormatter.ofPattern("EEE d", Locale.US)

@Composable
fun PlanSheet(
    friend: UserSummary,
    start: String,
    end: String,
    onDismiss: () -> Unit,
    onPlanned: () -> Unit,
    planViewModel: PlanViewModel = hiltViewModel(key = "plan-${friend.id}")
) {
    val uiState by planViewModel.uiState.collectAsStateWithLifecycle()
    val days = remember(start, end) {
        val from = maxOf(LocalDate.parse(start), LocalDate.now())
        val to = LocalDate.parse(end)
        generateSequence(from) { it.plusDays(1) }.takeWhile { it <= to }.toList()
    }

    OrbitSheet(onDismiss = onDismiss) {
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(Padding.medium)
        ) {
            Avatar(user = friend, size = Sizes.avatarSmall)
            Text(
                text = "make a plan with ${firstName(friend.name)}",
                style = MaterialTheme.typography.titleMedium
            )
        }

        SectionLabel("activity", modifier = Modifier.padding(top = Padding.section, bottom = Padding.small))
        OrbitTextField(
            value = uiState.title,
            onValueChange = planViewModel::setTitle,
            placeholder = "late-night drive, boba..."
        )

        SectionLabel("pick a day", modifier = Modifier.padding(top = Padding.section, bottom = Padding.small))
        LazyRow(horizontalArrangement = Arrangement.spacedBy(Padding.small)) {
            items(days) { day ->
                Chip(
                    text = day.format(ChipFormatter).lowercase(),
                    selected = uiState.date == day,
                    onClick = { planViewModel.setDate(day) }
                )
            }
        }

        uiState.error?.let {
            Text(text = it, style = MaterialTheme.typography.bodyMedium, color = ErrorRed, modifier = Modifier.padding(top = Padding.small))
        }

        PrimaryButton(
            text = "save plan",
            onClick = { planViewModel.submit(friend.id, onPlanned) },
            enabled = uiState.canSubmit,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = Padding.section)
        )
    }
}
