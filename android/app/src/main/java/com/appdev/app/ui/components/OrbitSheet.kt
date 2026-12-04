package com.appdev.app.ui.components

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ColumnScope
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import com.appdev.app.ui.theme.Padding
import com.appdev.app.ui.theme.Radius
import com.appdev.app.ui.theme.Sheet

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun OrbitSheet(
    onDismiss: () -> Unit,
    content: @Composable ColumnScope.() -> Unit
) {
    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true),
        containerColor = Sheet,
        scrimColor = Color.Black.copy(alpha = 0.55f),
        shape = RoundedCornerShape(topStart = Radius.sheet, topEnd = Radius.sheet)
    ) {
        Column(
            modifier = Modifier
                .padding(horizontal = Padding.screen)
                .padding(bottom = Padding.section)
                .navigationBarsPadding(),
            content = content
        )
    }
}
