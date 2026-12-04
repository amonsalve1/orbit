package com.appdev.app.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import coil3.compose.AsyncImage
import com.appdev.app.data.model.CatalogItem
import com.appdev.app.data.model.SearchKind
import com.appdev.app.ui.theme.CardBorder
import kotlin.math.abs

private val CoverPalettes = listOf(
    listOf(Color(0xFFD88A6A), Color(0xFF5C5A1E)),
    listOf(Color(0xFFC66BD6), Color(0xFF5A1A3C)),
    listOf(Color(0xFFD86A6A), Color(0xFF5C3A1E)),
    listOf(Color(0xFF6A8AD8), Color(0xFF2A1E5C)),
    listOf(Color(0xFF8A6AD8), Color(0xFF5A1A6C)),
    listOf(Color(0xFF6AC8B8), Color(0xFF1E3C5C))
)

fun coverColor(title: String): Color = CoverPalettes[abs(title.hashCode()) % CoverPalettes.size].first()

fun largeArt(url: String?): String? = url?.replace("100x100bb", "600x600bb")

@Composable
fun Cover(
    item: CatalogItem,
    width: Dp,
    modifier: Modifier = Modifier,
    large: Boolean = false
) {
    val kind = SearchKind.from(item.kind)
    val shape = RoundedCornerShape(if (large) 14.dp else 10.dp)
    val palette = CoverPalettes[abs(item.title.hashCode()) % CoverPalettes.size]

    Box(
        modifier = modifier
            .width(width)
            .aspectRatio(if (kind.square) 1f else 2f / 3f)
            .clip(shape)
            .background(Brush.linearGradient(palette))
            .border(1.dp, CardBorder, shape)
    ) {
        if (item.imageUrl == null) {
            Text(
                text = item.title.lowercase(),
                style = MaterialTheme.typography.bodyLarge,
                fontWeight = FontWeight.Medium,
                fontSize = (width.value / 7).coerceIn(10f, 40f).sp,
                lineHeight = (width.value / 6.5f).coerceIn(11f, 44f).sp,
                color = Color.White,
                maxLines = 3,
                modifier = Modifier
                    .align(Alignment.BottomStart)
                    .padding(width / 14)
            )
        } else {
            AsyncImage(
                model = if (large) largeArt(item.imageUrl) else item.imageUrl,
                contentDescription = item.title,
                contentScale = ContentScale.Crop,
                modifier = Modifier.fillMaxSize()
            )
        }
    }
}
