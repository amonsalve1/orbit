package com.appdev.app.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.sp
import coil3.compose.AsyncImage
import com.appdev.app.data.model.UserSummary
import com.appdev.app.ui.theme.SurfaceGlass
import com.appdev.app.ui.theme.TextMain
import com.appdev.app.util.initials
import com.appdev.app.util.mediaUrl

@Composable
fun Avatar(
    user: UserSummary,
    size: Dp,
    modifier: Modifier = Modifier
) {
    Avatar(name = user.name, url = user.avatarUrl, size = size, modifier = modifier)
}

@Composable
fun Avatar(
    name: String,
    url: String?,
    size: Dp,
    modifier: Modifier = Modifier
) {
    Box(
        modifier = modifier
            .size(size)
            .clip(CircleShape)
            .background(SurfaceGlass.copy(alpha = 0.12f)),
        contentAlignment = Alignment.Center
    ) {
        if (url == null) {
            Text(
                text = initials(name),
                style = MaterialTheme.typography.bodyMedium,
                fontSize = (size.value * 0.36f).sp,
                color = TextMain
            )
        } else {
            AsyncImage(
                model = mediaUrl(url),
                contentDescription = name,
                contentScale = ContentScale.Crop,
                modifier = Modifier.fillMaxSize()
            )
        }
    }
}
