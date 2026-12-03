package com.appdev.app.ui.components

import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.DatePickerDefaults
import androidx.compose.material3.DateRangePicker
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.rememberDateRangePickerState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.HomeDate
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.Mint
import com.appdev.app.ui.theme.OnLight
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Sheet
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.util.toLocalDate
import com.appdev.app.util.toUtcMillis
import com.appdev.app.viewmodel.HomeDatesViewModel
import java.time.LocalDate

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeDatesSheet(
    existing: HomeDate?,
    onDismiss: () -> Unit,
    onSaved: () -> Unit,
    homeDatesViewModel: HomeDatesViewModel = hiltViewModel()
) {
    val uiState by homeDatesViewModel.uiState.collectAsStateWithLifecycle()
    val today = LocalDate.now()
    val pickerState = rememberDateRangePickerState(
        initialSelectedStartDateMillis = (existing?.startDate?.let(LocalDate::parse) ?: today).toUtcMillis(),
        initialSelectedEndDateMillis = (existing?.endDate?.let(LocalDate::parse) ?: today.plusDays(14)).toUtcMillis()
    )
    val start = pickerState.selectedStartDateMillis?.toLocalDate()
    val end = pickerState.selectedEndDateMillis?.toLocalDate()

    OrbitSheet(onDismiss = onDismiss) {
        SectionLabel("when are you home")

        DateRangePicker(
            state = pickerState,
            title = null,
            headline = null,
            showModeToggle = false,
            colors = DatePickerDefaults.colors(
                containerColor = Sheet,
                dayContentColor = TextMain,
                selectedDayContainerColor = TextMain,
                selectedDayContentColor = OnLight,
                dayInSelectionRangeContainerColor = Mint.copy(alpha = 0.25f),
                todayDateBorderColor = Mint,
                todayContentColor = Mint
            ),
            modifier = Modifier.heightIn(max = 440.dp)
        )

        uiState.error?.let {
            Text(text = it, style = MaterialTheme.typography.bodyMedium, color = ErrorRed)
        }

        PrimaryButton(
            text = "save dates",
            onClick = {
                if (start != null && end != null) homeDatesViewModel.save(existing, start, end, onSaved)
            },
            enabled = start != null && end != null && !uiState.isSubmitting,
            modifier = Modifier
                .fillMaxWidth()
                .padding(top = Padding.medium)
        )
    }
}
