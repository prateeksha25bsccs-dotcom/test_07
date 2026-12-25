package com.example.strengthspotter.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowForward
import androidx.compose.material.icons.filled.AutoAwesome
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.Lightbulb
import androidx.compose.material.icons.filled.School
import androidx.compose.material.icons.filled.Work
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.strengthspotter.domain.Logic
import com.example.strengthspotter.ui.MainViewModel
import com.example.strengthspotter.ui.Route
import com.example.strengthspotter.ui.components.ProgressBar
import com.example.strengthspotter.ui.components.SectionTitle
import com.example.strengthspotter.ui.components.SoftCard
import com.example.strengthspotter.ui.components.StatTile
import com.example.strengthspotter.ui.components.StrengthPill
import com.example.strengthspotter.ui.components.TopBar
import com.example.strengthspotter.ui.theme.AppColors
import java.time.LocalDate

@Composable
fun HomeScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    val data = state.userData
    val catalog = state.catalog
    val profile = data?.profile
    val topIds = data?.quizResults?.firstOrNull()?.topStrengthIdsCsv?.let { Logic.split(it) } ?: emptyList()
    val strengthById = catalog?.strengths?.associateBy { it.id } ?: emptyMap()
    val dayOfYear = LocalDate.now().dayOfYear
    val todayPrompt = catalog?.prompts?.let { prompts ->
        val topSet = topIds.toSet()
        prompts.firstOrNull { it.strengthId in topSet && it.id % 3 == dayOfYear % 3 }
            ?: prompts.firstOrNull { it.strengthId == topIds.firstOrNull() }
            ?: prompts[dayOfYear % prompts.size]
    }
    val completedToday = data?.savedActivities?.count { it.completedOn == Logic.dateKey() } ?: 0
    val dailyGoal = profile?.dailyGoal ?: 2
    val totalCompleted = data?.savedActivities?.count { it.completedOn != null } ?: 0
    val streak = Logic.streakOf(
        (data?.history?.filter { it.eventType != "badge" }?.map { it.date }?.toSet() ?: emptySet()) +
            (data?.savedActivities?.mapNotNull { it.completedOn } ?: emptySet()),
    )

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
    ) {
        TopBar(
            title = "Hi, ${profile?.username ?: "Friend"} 👋",
            onBack = null,
            trailing = {
                IconButton(onClick = { vm.navigate(Route.Profile) }) {
                    Icon(Icons.Default.EmojiEvents, contentDescription = "Profile", tint = AppColors.Purple)
                }
            },
        )

        SoftCard(gradient = true) {
            Column {
                Text("Your character strengths journey", fontSize = 13.sp, color = AppColors.PurpleDark, fontWeight = FontWeight.SemiBold)
                Spacer(Modifier.height(6.dp))
                Text(
                    if (topIds.isEmpty()) "Take the 24-question quiz to discover your Top 5 strengths."
                    else "Your Top 5: ${topIds.take(5).mapNotNull { strengthById[it]?.name }.joinToString(", ")}",
                    fontSize = 17.sp, fontWeight = FontWeight.Bold,
                )
                Spacer(Modifier.height(14.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    androidx.compose.material3.Button(
                        onClick = { if (topIds.isEmpty()) vm.startQuiz() else vm.navigate(Route.Results) },
                        shape = androidx.compose.foundation.shape.RoundedCornerShape(12.dp),
                        colors = androidx.compose.material3.ButtonDefaults.buttonColors(
                            containerColor = AppColors.Purple, contentColor = androidx.compose.ui.graphics.Color.White,
                        ),
                    ) {
                        Text(if (topIds.isEmpty()) "Take the quiz" else "View results")
                    }
                    androidx.compose.material3.OutlinedButton(
                        onClick = { vm.navigate(Route.Library) },
                        shape = androidx.compose.foundation.shape.RoundedCornerShape(12.dp),
                    ) { Text("Explore 24 strengths") }
                }
            }
        }

        SectionTitle("Today's prompt", "All prompts") { vm.navigate(Route.Activities(0)) }
        SoftCard {
            if (todayPrompt == null) {
                Text("Prompts load once the catalogue is ready.", color = AppColors.Muted)
            } else {
                Row(verticalAlignment = Alignment.Top) {
                    Icon(Icons.Default.Lightbulb, contentDescription = null, tint = AppColors.Amber)
                    Spacer(Modifier.padding(10.dp))
                    Column(Modifier.weight(1f)) {
                        Text(todayPrompt.title, fontSize = 17.sp, fontWeight = FontWeight.Bold)
                        Spacer(Modifier.height(6.dp))
                        Text(todayPrompt.message, fontSize = 14.sp, color = AppColors.Muted, lineHeight = 20.sp)
                        Spacer(Modifier.height(10.dp))
                        StrengthPill(
                            strengthById[todayPrompt.strengthId]?.name ?: "Strength",
                            AppColors.Blue,
                        ) { vm.navigate(Route.StrengthDetail(todayPrompt.strengthId)) }
                    }
                }
            }
        }

        SectionTitle("Daily goal")
        SoftCard {
            Text("$completedToday of $dailyGoal activities completed today", fontWeight = FontWeight.SemiBold)
            Spacer(Modifier.height(10.dp))
            ProgressBar(completedToday.toFloat() / dailyGoal.coerceAtLeast(1).toFloat())
            Spacer(Modifier.height(12.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                QuickAction("Study activity", Icons.Default.School, AppColors.Purple, Modifier.weight(1f)) { vm.navigate(Route.Activities(0)) }
                QuickAction("Work activity", Icons.Default.Work, AppColors.Blue, Modifier.weight(1f)) { vm.navigate(Route.Activities(1)) }
            }
        }

                SectionTitle("Daily challenge", "Open") { vm.navigate(Route.Challenges) }
        SoftCard {
            val challenge = data?.challenges?.firstOrNull { it.date == Logic.dateKey() }
            Text(challenge?.title ?: "Your personalised challenge is ready", fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(6.dp))
            Text(challenge?.description ?: "Open Daily Challenges to see today's strength action.", fontSize = 13.sp, color = AppColors.Muted)
        }

        SectionTitle("Motivation")
        SoftCard(gradient = true) {
            val quote = com.example.strengthspotter.data.Catalog.motivationalQuotes[LocalDate.now().dayOfYear % com.example.strengthspotter.data.Catalog.motivationalQuotes.size]
            Text("\"${quote}\"", fontSize = 15.sp, fontWeight = FontWeight.SemiBold, lineHeight = 22.sp)
        }
SectionTitle("At a glance", "Details") { vm.navigate(Route.Progress) }
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            StatTile("$totalCompleted", "Activities", AppColors.Purple)
            StatTile("$streak", "Day streak", AppColors.Blue)
            StatTile("${state.badges.size}", "Badges", AppColors.Amber)
            StatTile("${data?.quizResults?.size ?: 0}", "Quizzes", AppColors.Success)
        }

        if (topIds.isNotEmpty()) {
            SectionTitle("Your Top 5 strengths", "Quiz history") { vm.navigate(Route.Results) }
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                topIds.take(5).forEach { id ->
                    StrengthPill(strengthById[id]?.name ?: id, AppColors.Purple) {
                        vm.navigate(Route.StrengthDetail(id))
                    }
                }
            }
        }

        SoftCard {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(Icons.Default.AutoAwesome, contentDescription = null, tint = AppColors.Purple)
                Spacer(Modifier.padding(10.dp))
                Column(Modifier.weight(1f)) {
                    Text("Weekly reflection", fontWeight = FontWeight.Bold)
                    Text("Record which strengths you used most this week.", fontSize = 13.sp, color = AppColors.Muted)
                }
                IconButton(onClick = { vm.navigate(Route.Reflect) }) {
                    Icon(Icons.AutoMirrored.Filled.ArrowForward, contentDescription = "Open reflection", tint = AppColors.Purple)
                }
            }
        }
        Spacer(Modifier.height(8.dp))
    }
}

@Composable
private fun QuickAction(label: String, icon: androidx.compose.ui.graphics.vector.ImageVector, tint: androidx.compose.ui.graphics.Color, modifier: Modifier = Modifier, onClick: () -> Unit) {
    androidx.compose.material3.Button(
        onClick = onClick,
        modifier = modifier.height(46.dp),
        shape = androidx.compose.foundation.shape.RoundedCornerShape(12.dp),
        colors = androidx.compose.material3.ButtonDefaults.buttonColors(
            containerColor = tint.copy(alpha = 0.12f), contentColor = tint,
        ),
    ) {
        Icon(icon, contentDescription = null, modifier = Modifier.padding(end = 6.dp))
        Text(label, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
    }
}
