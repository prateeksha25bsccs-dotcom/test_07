package com.example.strengthspotter.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material3.Icon
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.strengthspotter.data.Catalog
import com.example.strengthspotter.domain.Logic
import com.example.strengthspotter.ui.MainViewModel
import com.example.strengthspotter.ui.Route
import com.example.strengthspotter.ui.components.ProgressBar
import com.example.strengthspotter.ui.components.SectionTitle
import com.example.strengthspotter.ui.components.SoftCard
import com.example.strengthspotter.ui.components.StatTile
import com.example.strengthspotter.ui.components.TopBar
import com.example.strengthspotter.ui.theme.AppColors
import java.time.LocalDate
import java.time.format.DateTimeFormatter

@Composable
fun ProgressScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    val data = state.userData
    val history = data?.history ?: emptyList()
    val completed = data?.savedActivities?.filter { it.completedOn != null } ?: emptyList()
    val streak = Logic.streakOf(
        history.filter { it.eventType != "badge" }.map { it.date }.toSet() + completed.mapNotNull { it.completedOn },
    )
    val totalPoints = history.sumOf { it.points }
    val strengthById = state.catalog?.strengths?.associateBy { it.id } ?: emptyMap()

    val dailyPoints = (6 downTo 0).map { offset ->
        val date = LocalDate.now().minusDays(offset.toLong())
        val key = date.format(Logic.dateFormat)
        date.dayOfWeek.getDisplayName(java.time.format.TextStyle.SHORT, java.util.Locale.getDefault()) to
            history.filter { it.date == key && it.eventType != "badge" }.sumOf { it.points }
    }
    val weeklyPoints = (3 downTo 0).map { offset ->
        val monday = Logic.mondayOf(LocalDate.now().minusWeeks(offset.toLong()))
        val end = monday.plusDays(6)
        val key = "${monday.format(Logic.dateFormat)} – ${end.format(DateTimeFormatter.ofPattern("dd MMM"))}"
        key to history.filter { it.date >= monday.format(Logic.dateFormat) && it.date <= end.format(Logic.dateFormat) && it.eventType != "badge" }
            .sumOf { it.points }
    }
    val strengthUsage = completed.groupBy { it.strengthId }.mapValues { it.value.size }
        .toList().sortedByDescending { it.second }.take(6)
    val maxUsage = strengthUsage.maxOfOrNull { it.second }?.coerceAtLeast(1) ?: 1

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        TopBar("Progress Dashboard", onBack = { vm.navigate(Route.Home) },
            trailing = {
                androidx.compose.material3.TextButton(onClick = { vm.navigate(Route.Badges) }) {
                    Text("Badges", color = AppColors.Purple, fontWeight = FontWeight.SemiBold)
                }
            })
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            StatTile("${data?.quizResults?.size ?: 0}", "Quizzes", AppColors.Purple)
            StatTile("${completed.size}", "Activities", AppColors.Blue)
            StatTile("$streak", "Streak", AppColors.Amber)
        }
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            StatTile("$totalPoints", "Points", AppColors.Success)
            StatTile("${data?.reflections?.size ?: 0}", "Reflections", AppColors.Purple)
            StatTile("${state.badges.size}", "Badges", AppColors.Amber)
        }

        SectionTitle("Weekly activity", "Last 7 days")
        BarChart(dailyPoints, height = 150.dp)

        SectionTitle("Monthly trend", "Last 4 weeks")
        BarChart(weeklyPoints, height = 140.dp)

        SectionTitle("Strengths you put into action")
        SoftCard {
            if (strengthUsage.isEmpty()) {
                Text("Complete activities from your plan to see which strengths you use most.", color = AppColors.Muted)
            } else {
                strengthUsage.forEach { (id, count) ->
                    Text("${strengthById[id]?.name ?: id} · $count", fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                    Spacer(Modifier.height(4.dp))
                    ProgressBar(count.toFloat() / maxUsage.toFloat(), color = AppColors.Blue)
                    Spacer(Modifier.height(8.dp))
                }
            }
        }

        SectionTitle("Quiz history", "View Top 5") { vm.navigate(Route.Results) }
        data?.quizResults?.take(5)?.forEach { result ->
            SoftCard {
                Text(
                    "${DateTimeFormatter.ofPattern("dd MMM yyyy").format(java.time.Instant.ofEpochMilli(result.takenAt)
                        .atZone(java.time.ZoneId.systemDefault()).toLocalDate())} · Top: ${Logic.split(result.topStrengthIdsCsv)
                        .take(3).mapNotNull { strengthById[it]?.name }.joinToString(", ")}",
                    fontSize = 13.sp, fontWeight = FontWeight.SemiBold,
                )
            }
        }

        SectionTitle("Recent progress")
        history.take(8).forEach { item ->
            SoftCard {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        Modifier.size(34.dp).background(AppColors.PurpleSoft, RoundedCornerShape(10.dp)),
                        contentAlignment = Alignment.Center,
                    ) {
                        Icon(
                            if (item.eventType == "badge") Icons.Default.EmojiEvents else Icons.Default.CheckCircle,
                            contentDescription = null, tint = AppColors.Purple, modifier = Modifier.size(18.dp),
                        )
                    }
                    Spacer(Modifier.padding(10.dp))
                    Column(Modifier.weight(1f)) {
                        Text(item.note.ifBlank { item.eventType.replaceFirstChar { it.uppercase() } }, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                        Text("${item.date} · ${item.eventType}", fontSize = 11.sp, color = AppColors.Muted)
                    }
                    if (item.points > 0) Text("+${item.points}", color = AppColors.Success, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                }
            }
        }
        Spacer(Modifier.height(16.dp))
    }
}

@Composable
private fun BarChart(points: List<Pair<String, Int>>, height: androidx.compose.ui.unit.Dp) {
    val max = points.maxOfOrNull { it.second }?.coerceAtLeast(1) ?: 1
    SoftCard {
        Row(
            modifier = Modifier.fillMaxWidth().height(height),
            verticalAlignment = Alignment.Bottom,
            horizontalArrangement = Arrangement.spacedBy(6.dp),
        ) {
            points.forEach { (label, value) ->
                Column(
                    modifier = Modifier.weight(1f).fillMaxHeight(),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Bottom,
                ) {
                    Text("$value", fontSize = 11.sp, fontWeight = FontWeight.Bold, color = AppColors.Purple)
                    Spacer(Modifier.height(4.dp))
                    Box(
                        modifier = Modifier
                            .fillMaxWidth(0.72f)
                            .fillMaxHeight((value.toFloat() / max.toFloat()).coerceIn(0.06f, 1f) * 0.78f)
                            .background(AppColors.HeroGradient, RoundedCornerShape(topStart = 8.dp, topEnd = 8.dp)),
                    )
                    Spacer(Modifier.height(6.dp))
                    Text(
                        label, fontSize = 10.sp, color = AppColors.Muted, maxLines = 1,
                        textAlign = TextAlign.Center,
                    )
                }
            }
        }
    }
}

@Composable
fun BadgesScreen(vm: MainViewModel) {
    val unlocked = vm.uiState.value.badges
    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        TopBar("Achievement Badges", onBack = { vm.navigate(Route.Progress) })
        SoftCard(gradient = true) {
            Text("${unlocked.size} of ${Catalog.badges.size} unlocked", fontSize = 18.sp, fontWeight = FontWeight.ExtraBold)
            Spacer(Modifier.height(6.dp))
            Text("Badges unlock automatically from real saved quiz results, activities, reflections and streaks.", fontSize = 13.sp, color = AppColors.Muted)
        }
        Catalog.badges.chunked(2).forEach { pair ->
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                pair.forEach { badge ->
                    val earned = badge.id in unlocked
                    Box(Modifier.weight(1f)) {
                        SoftCard {
                            Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxWidth()) {
                                Box(
                                    Modifier.size(54.dp).then(
                                        if (earned) Modifier.background(AppColors.HeroGradient, RoundedCornerShape(16.dp))
                                        else Modifier.background(AppColors.Line, RoundedCornerShape(16.dp)),
                                    ),
                                    contentAlignment = Alignment.Center,
                                ) {
                                    Icon(
                                        if (earned) Icons.Default.EmojiEvents else Icons.Default.Lock,
                                        contentDescription = null,
                                        tint = if (earned) Color.White else AppColors.Muted,
                                        modifier = Modifier.size(28.dp),
                                    )
                                }
                                Spacer(Modifier.height(10.dp))
                                Text(badge.title, fontWeight = FontWeight.Bold, fontSize = 14.sp, textAlign = TextAlign.Center)
                                Spacer(Modifier.height(4.dp))
                                Text(badge.description, fontSize = 11.sp, color = AppColors.Muted, textAlign = TextAlign.Center)
                                Spacer(Modifier.height(6.dp))
                                Text(if (earned) "UNLOCKED ✓" else "LOCKED", fontSize = 10.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = if (earned) AppColors.Success else AppColors.Muted)
                            }
                        }
                    }
                }
            }
        }
        Spacer(Modifier.height(16.dp))
    }
}
