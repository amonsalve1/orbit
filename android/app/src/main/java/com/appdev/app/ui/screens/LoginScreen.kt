package com.appdev.app.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.hilt.lifecycle.viewmodel.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.appdev.app.data.model.Mood
import com.appdev.app.ui.components.OrbitBackground
import com.appdev.app.ui.components.OrbitTextField
import com.appdev.app.ui.components.Planet
import com.appdev.app.ui.components.PrimaryButton
import com.appdev.app.ui.components.SecondaryButton
import com.appdev.app.ui.theme.ErrorRed
import com.appdev.app.ui.theme.OrbitTheme
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.TextMuted
import com.appdev.app.viewmodel.LoginMode
import com.appdev.app.viewmodel.LoginUiState
import com.appdev.app.viewmodel.LoginViewModel

@Composable
fun LoginScreen(
    loginViewModel: LoginViewModel = hiltViewModel()
) {
    val uiState by loginViewModel.uiState.collectAsStateWithLifecycle()

    LoginScreenContent(
        uiState = uiState,
        onNameChange = loginViewModel::setName,
        onUsernameChange = loginViewModel::setUsername,
        onPasswordChange = loginViewModel::setPassword,
        onSubmit = loginViewModel::submit,
        onSwitchMode = loginViewModel::switchMode
    )
}

@Composable
private fun LoginScreenContent(
    uiState: LoginUiState,
    onNameChange: (String) -> Unit,
    onUsernameChange: (String) -> Unit,
    onPasswordChange: (String) -> Unit,
    onSubmit: () -> Unit,
    onSwitchMode: () -> Unit
) {
    OrbitBackground {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .safeDrawingPadding()
                .imePadding()
                .padding(horizontal = Padding.screen),
            verticalArrangement = Arrangement.spacedBy(Padding.medium),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Spacer(modifier = Modifier.weight(1f))

            Planet(mood = Mood.OKAY, size = 96.dp, showFace = true)

            Text(
                text = "orbit",
                style = MaterialTheme.typography.titleLarge,
                modifier = Modifier.padding(top = Padding.medium)
            )
            Text(
                text = "for friends who moved away",
                style = MaterialTheme.typography.bodyMedium,
                color = TextMuted,
                modifier = Modifier.padding(bottom = Padding.section)
            )

            if (uiState.mode == LoginMode.REGISTER) {
                OrbitTextField(
                    value = uiState.name,
                    onValueChange = onNameChange,
                    placeholder = "name",
                    keyboardOptions = KeyboardOptions(
                        capitalization = KeyboardCapitalization.Words,
                        imeAction = ImeAction.Next
                    )
                )
            }

            OrbitTextField(
                value = uiState.username,
                onValueChange = onUsernameChange,
                placeholder = "username",
                keyboardOptions = KeyboardOptions(autoCorrectEnabled = false, imeAction = ImeAction.Next)
            )

            OrbitTextField(
                value = uiState.password,
                onValueChange = onPasswordChange,
                placeholder = "password",
                visualTransformation = PasswordVisualTransformation(),
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password, imeAction = ImeAction.Done)
            )

            uiState.error?.let {
                Text(
                    text = it,
                    style = MaterialTheme.typography.bodyMedium,
                    color = ErrorRed,
                    textAlign = TextAlign.Center,
                    modifier = Modifier.fillMaxWidth()
                )
            }

            Spacer(modifier = Modifier.height(Padding.small))

            PrimaryButton(
                text = if (uiState.isSubmitting) "..." else uiState.submitTitle,
                onClick = onSubmit,
                enabled = uiState.canSubmit,
                modifier = Modifier.fillMaxWidth()
            )

            Spacer(modifier = Modifier.weight(1f))

            SecondaryButton(
                text = uiState.switchTitle,
                onClick = onSwitchMode,
                modifier = Modifier.padding(bottom = Padding.large)
            )
        }
    }
}

@Preview
@Composable
private fun LoginScreenPreview() {
    OrbitTheme {
        LoginScreenContent(
            uiState = LoginUiState(),
            onNameChange = {},
            onUsernameChange = {},
            onPasswordChange = {},
            onSubmit = {},
            onSwitchMode = {}
        )
    }
}
