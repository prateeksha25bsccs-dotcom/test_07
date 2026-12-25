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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Checkbox
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.strengthspotter.data.Catalog
import com.example.strengthspotter.domain.Logic
import com.example.strengthspotter.ui.MainViewModel
import com.example.strengthspotter.ui.Route
import com.example.strengthspotter.ui.components.PrimaryButton
import com.example.strengthspotter.ui.components.SectionTitle
import com.example.strengthspotter.ui.components.SoftCard
import com.example.strengthspotter.ui.components.StrengthPill
import com.example.strengthspotter.ui.components.TopBar
import com.example.strengthspotter.ui.theme.AppColors

@Composable
fun ChallengesScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    val data = state.userData
    val today = Logic.dateKey()
    LaunchedEffect(state.accountId) { vm.ensureTodayChallenge() }
    val challenge = data?.challenges?.firstOrNull { it.date == today } ?: data?.challenges?.firstOrNull()
    val strengthName = state.catalog?.strengths?.firstOrNull { it.id == challenge?.strengthId }?.name ?: challenge?.strengthId ?: "Strength"
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        TopBar("Daily Challenge", onBack = { vm.navigate(Route.Home) })
        SoftCard(gradient = true) {
            Text("Today's challenge", fontSize = 13.sp, color = AppColors.PurpleDark, fontWeight = FontWeight.SemiBold)
            Spacer(Modifier.height(8.dp))
            Text(challenge?.title ?: "Preparing your challenge...", fontSize = 20.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(8.dp))
            Text(challenge?.description ?: "A personalised strength challenge will appear here.", fontSize = 14.sp, color = AppColors.Muted)
            Spacer(Modifier.height(10.dp))
            StrengthPill(strengthName, AppColors.Blue)
            Spacer(Modifier.height(12.dp))
            if (challenge != null) {
                Button(
                    onClick = { vm.setChallengeCompleted(challenge, !challenge.completed) },
                    shape = RoundedCornerShape(12.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = if (challenge.completed) AppColors.Success else AppColors.Purple),
                ) { Text(if (challenge.completed) "Completed ?" else "Mark challenge complete") }
            }
        }
        SectionTitle("Recent challenges")
        data?.challenges.orEmpty().forEach { item ->
            SoftCard {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(item.title, fontWeight = FontWeight.Bold)
                        Text(item.date, fontSize = 12.sp, color = AppColors.Muted)
                    }
                    Text(if (item.completed) "Done" else "Pending", color = if (item.completed) AppColors.Success else AppColors.Muted, fontWeight = FontWeight.SemiBold)
                }
            }
        }
    }
}

@Composable
fun FavoritesScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    val favIds = state.userData?.favorites?.map { it.strengthId }?.toSet() ?: emptySet()
    val strengths = state.catalog?.strengths ?: emptyList()
    val favorites = strengths.filter { it.id in favIds }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        TopBar("Favourite Strengths", onBack = { vm.navigate(Route.Home) })
        SoftCard(gradient = true) {
            Text("Save the strengths you want to focus on.", fontWeight = FontWeight.SemiBold)
            Text("Tap a strength to open details, or use the heart on the detail screen.", fontSize = 13.sp, color = AppColors.Muted)
        }
        SectionTitle("Your favourites (${favorites.size})")
        if (favorites.isEmpty()) SoftCard { Text("No favourite strengths yet. Open a strength and mark it as favourite.", color = AppColors.Muted) }
        favorites.forEach { s ->
            SoftCard {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(s.name, fontWeight = FontWeight.Bold)
                        Text(s.category, fontSize = 12.sp, color = AppColors.Muted)
                    }
                    OutlinedButton(onClick = { vm.navigate(Route.StrengthDetail(s.id)) }) { Text("Open") }
                }
            }
        }
        SectionTitle("All strengths")
        strengths.forEach { s ->
            Row(Modifier.fillMaxWidth().padding(vertical = 4.dp), verticalAlignment = Alignment.CenterVertically) {
                Text(s.name, modifier = Modifier.weight(1f))
                OutlinedButton(onClick = { vm.toggleFavorite(s.id) }) { Text(if (s.id in favIds) "Remove" else "Add") }
            }
        }
    }
}

@Composable
fun FeedbackScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    var rating by remember { mutableIntStateOf(5) }
    var message by remember { mutableStateOf("") }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        TopBar("Feedback", onBack = { vm.navigate(Route.Home) })
        SoftCard {
            Text("How is StrengthSpotter helping you?", fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(8.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                (1..5).forEach { n ->
                    Button(onClick = { rating = n }, colors = ButtonDefaults.buttonColors(containerColor = if (rating == n) AppColors.Purple else AppColors.PurpleSoft, contentColor = if (rating == n) Color.White else AppColors.PurpleDark)) { Text("$n") }
                }
            }
            Spacer(Modifier.height(10.dp))
            OutlinedTextField(value = message, onValueChange = { message = it }, label = { Text("Your feedback") }, modifier = Modifier.fillMaxWidth(), minLines = 4, shape = RoundedCornerShape(12.dp))
            Spacer(Modifier.height(10.dp))
            PrimaryButton("Submit feedback", onClick = { vm.submitFeedback(rating, message); message = "" })
        }
        SectionTitle("Your previous feedback")
        state.userData?.feedback.orEmpty().forEach { f ->
            SoftCard {
                Text("Rating: ${f.rating}/5", fontWeight = FontWeight.Bold, color = AppColors.Purple)
                Spacer(Modifier.height(4.dp))
                Text(f.message, fontSize = 13.sp)
            }
        }
    }
}

@Composable
fun SettingsScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    val profile = state.userData?.profile
    var hour by remember(profile?.reminderHour) { mutableIntStateOf(profile?.reminderHour ?: 20) }
    var minute by remember(profile?.reminderMinute) { mutableIntStateOf(profile?.reminderMinute ?: 0) }
    var enabled by remember(profile?.remindersEnabled) { mutableStateOf(profile?.remindersEnabled ?: false) }
    var backupText by remember { mutableStateOf("") }
    var importText by remember { mutableStateOf("") }

    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        TopBar("Settings & Data", onBack = { vm.navigate(Route.Profile) })
        SoftCard {
            Text("Daily reminder notification", fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(6.dp))
            Text("Get a gentle local reminder to use a strength. No internet or tracking.", fontSize = 13.sp, color = AppColors.Muted)
            Spacer(Modifier.height(8.dp))
            Row(verticalAlignment = Alignment.CenterVertically) {
                Checkbox(checked = enabled, onCheckedChange = { enabled = it })
                Text("Enable daily reminder")
            }
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
                OutlinedTextField(value = hour.toString(), onValueChange = { hour = it.filter(Char::isDigit).take(2).toIntOrNull()?.coerceIn(0,23) ?: hour }, label = { Text("Hour (0-23)") }, modifier = Modifier.weight(1f))
                OutlinedTextField(value = minute.toString(), onValueChange = { minute = it.filter(Char::isDigit).take(2).toIntOrNull()?.coerceIn(0,59) ?: minute }, label = { Text("Minute") }, modifier = Modifier.weight(1f))
            }
            Spacer(Modifier.height(10.dp))
            PrimaryButton("Save reminder settings", onClick = { vm.updateReminder(enabled, hour, minute) })
        }

        SoftCard {
            Text("Data backup & recovery", fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(6.dp))
            Text("Export your personal data as JSON, keep it safe, and restore it on this device after reinstall/sign-in.", fontSize = 13.sp, color = AppColors.Muted)
            Spacer(Modifier.height(10.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedButton(onClick = { vm.exportBackup { backupText = it ?: backupText } }, modifier = Modifier.weight(1f)) { Text("Create backup") }
                OutlinedButton(onClick = { if (importText.isNotBlank()) vm.importBackup(importText) else vm.toast("Paste backup JSON first") }, modifier = Modifier.weight(1f)) { Text("Restore backup") }
            }
            if (backupText.isNotBlank()) {
                Spacer(Modifier.height(8.dp))
                OutlinedTextField(value = backupText, onValueChange = { backupText = it }, label = { Text("Backup JSON (copy/save this)") }, modifier = Modifier.fillMaxWidth(), minLines = 5)
            }
            Spacer(Modifier.height(8.dp))
            OutlinedTextField(value = importText, onValueChange = { importText = it }, label = { Text("Paste backup JSON to restore") }, modifier = Modifier.fillMaxWidth(), minLines = 4)
        }

        SoftCard {
            Text("Privacy", fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(6.dp))
            Text("No ads, no trackers, no unnecessary permissions. Data is stored locally in Room; passwords are salted PBKDF2 hashes; session is stored in encrypted shared preferences.", fontSize = 13.sp, color = AppColors.Muted)
        }
    }
}
