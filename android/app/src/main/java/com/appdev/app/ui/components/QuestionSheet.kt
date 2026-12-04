package com.appdev.app.ui.components

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.blur
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.Question
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.viewmodel.QuestionViewModel

@Composable
fun QuestionSheet(
    question: Question,
    name: String,
    onDismiss: () -> Unit,
    onAnswered: () -> Unit,
    questionViewModel: QuestionViewModel = hiltViewModel(key = "question-${question.id}")
) {
    val uiState by questionViewModel.uiState.collectAsStateWithLifecycle()
    val answered = question.mine != null

    OrbitSheet(onDismiss = onDismiss) {
        SectionLabel("pair question")
        Text(
            text = question.text,
            style = MaterialTheme.typography.titleLarge,
            modifier = Modifier.padding(top = Padding.small, bottom = Padding.section)
        )

        GlassCard {
            SectionLabel(name.lowercase())
            Text(
                text = question.theirs ?: if (answered) "hasn't answered yet" else "an answer is waiting for you",
                style = MaterialTheme.typography.bodyLarge,
                color = if (answered) TextMuted else TextMuted.copy(alpha = 0.6f),
                modifier = Modifier
                    .padding(top = 4.dp)
                    .then(if (answered) Modifier else Modifier.blur(6.dp))
            )
        }

        if (answered) {
            Column(modifier = Modifier.padding(top = Padding.large), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                SectionLabel("you")
                Text(text = question.mine.orEmpty(), style = MaterialTheme.typography.bodyLarge)
            }
        } else {
            OrbitTextField(
                value = uiState.text,
                onValueChange = questionViewModel::setText,
                placeholder = "type your answer",
                singleLine = false,
                modifier = Modifier.padding(top = Padding.section)
            )

            uiState.error?.let {
                Text(text = it, style = MaterialTheme.typography.bodyMedium, color = ErrorRed, modifier = Modifier.padding(top = Padding.small))
            }

            PrimaryButton(
                text = "send",
                onClick = { questionViewModel.submit(question.id, onAnswered) },
                enabled = uiState.canSubmit,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = Padding.large)
            )
        }
    }
}
