package com.example.strengthspotter.ui.theme

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp

object AppColors {
    val Purple = Color(0xFF5B3CC4)
    val PurpleDark = Color(0xFF3F2799)
    val PurpleSoft = Color(0xFFF1EDFF)
    val Blue = Color(0xFF2E6BE6)
    val BlueSoft = Color(0xFFEAF1FF)
    val Ink = Color(0xFF1A1A2E)
    val Muted = Color(0xFF63677A)
    val Surface = Color(0xFFFFFFFF)
    val Canvas = Color(0xFFF7F8FD)
    val Line = Color(0xFFE5E8F2)
    val Success = Color(0xFF1D9A6C)
    val Amber = Color(0xFFE8A838)
    val Error = Color(0xFFD93B4B)
    val HeroGradient = Brush.linearGradient(listOf(Purple, Blue))
    val CardGradient = Brush.linearGradient(listOf(PurpleSoft, BlueSoft))
    val accentList = listOf(Purple, Blue, Color(0xFF7B4FD8), Color(0xFF4B8BF0))
}

@Composable
fun StrengthSpotterTheme(content: @Composable () -> Unit) {
    val scheme = lightColorScheme(
        primary = AppColors.Purple,
        onPrimary = Color.White,
        primaryContainer = AppColors.PurpleSoft,
        onPrimaryContainer = AppColors.PurpleDark,
        secondary = AppColors.Blue,
        onSecondary = Color.White,
        secondaryContainer = AppColors.BlueSoft,
        onSecondaryContainer = Color(0xFF17459E),
        background = AppColors.Canvas,
        onBackground = AppColors.Ink,
        surface = AppColors.Surface,
        onSurface = AppColors.Ink,
        surfaceVariant = AppColors.Canvas,
        onSurfaceVariant = AppColors.Muted,
        outline = AppColors.Line,
        error = Color(0xFFD93B4B),
    )
    val typography = Typography(
        headlineLarge = TextStyle(fontSize = 30.sp, fontWeight = FontWeight.ExtraBold, color = AppColors.Ink),
        headlineMedium = TextStyle(fontSize = 24.sp, fontWeight = FontWeight.Bold, color = AppColors.Ink),
        titleLarge = TextStyle(fontSize = 19.sp, fontWeight = FontWeight.Bold, color = AppColors.Ink),
        titleMedium = TextStyle(fontSize = 16.sp, fontWeight = FontWeight.SemiBold, color = AppColors.Ink),
        bodyMedium = TextStyle(fontSize = 14.sp, color = AppColors.Ink),
        bodySmall = TextStyle(fontSize = 12.sp, color = AppColors.Muted),
        labelLarge = TextStyle(fontSize = 14.sp, fontWeight = FontWeight.SemiBold),
    )
    MaterialTheme(colorScheme = scheme, typography = typography, content = content)
}

@Composable
fun HeroBackground(modifier: Modifier = Modifier, content: @Composable () -> Unit) {
    Box(modifier.background(AppColors.HeroGradient)) { content() }
}
