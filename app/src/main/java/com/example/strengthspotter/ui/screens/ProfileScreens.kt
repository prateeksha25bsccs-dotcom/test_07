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
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.strengthspotter.ui.MainViewModel
import com.example.strengthspotter.ui.Route
import com.example.strengthspotter.ui.components.BrandMark
import com.example.strengthspotter.ui.components.Field
import com.example.strengthspotter.ui.components.LabeledRow
import com.example.strengthspotter.ui.components.SectionTitle
import com.example.strengthspotter.ui.components.SoftCard
import com.example.strengthspotter.ui.components.TopBar
import com.example.strengthspotter.ui.theme.AppColors

@Composable
fun ProfileScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    val profile = state.userData?.profile ?: return
    var username by remember(profile.username) { mutableStateOf(profile.username) }
    var bio by remember(profile.bio) { mutableStateOf(profile.bio) }
    var goal by remember(profile.dailyGoal) { mutableIntStateOf(profile.dailyGoal) }
    var currentPassword by remember { mutableStateOf("") }
    var newPassword by remember { mutableStateOf("") }
    var confirmPassword by remember { mutableStateOf("") }
    var showPasswords by remember { mutableStateOf(false) }
    var confirmDelete by remember { mutableStateOf(false) }

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        TopBar("Profile & Account", onBack = { vm.navigate(Route.Home) })
        SoftCard(gradient = true) {
            Row {
                BrandMark(size = 56)
                Spacer(Modifier.padding(12.dp))
                Column {
                    Text(profile.username, fontSize = 20.sp, fontWeight = FontWeight.ExtraBold)
                    Text(profile.email, fontSize = 13.sp, color = AppColors.Muted)
                }
            }
        }
        SectionTitle("Edit profile")
        SoftCard {
            Field(username, { username = it }, "Username")
            Spacer(Modifier.height(10.dp))
            Field(bio, { bio = it }, "Short bio (optional)", singleLine = false)
            Spacer(Modifier.height(12.dp))
            Text("Daily activity goal: $goal", fontWeight = FontWeight.SemiBold)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                (1..5).forEach { n ->
                    Button(
                        onClick = { goal = n },
                        modifier = Modifier.weight(1f).height(42.dp),
                        shape = RoundedCornerShape(10.dp),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = if (goal == n) AppColors.Purple else AppColors.PurpleSoft,
                            contentColor = if (goal == n) Color.White else AppColors.PurpleDark,
                        ),
                    ) { Text("$n") }
                }
            }
            Spacer(Modifier.height(12.dp))
            Button(
                onClick = { vm.updateProfile(profile.copy(username = username, bio = bio, dailyGoal = goal)) },
                modifier = Modifier.fillMaxWidth().height(48.dp),
                shape = RoundedCornerShape(14.dp),
                colors = ButtonDefaults.buttonColors(containerColor = AppColors.Purple),
            ) { Text("Save profile changes") }
        }
        SectionTitle("Security")
        SoftCard {
            Text("Change password", fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(10.dp))
            Field(currentPassword, { currentPassword = it }, "Current password", password = true,
                showPassword = showPasswords, onTogglePassword = { showPasswords = !showPasswords })
            Spacer(Modifier.height(8.dp))
            Field(newPassword, { newPassword = it }, "New password", password = true,
                showPassword = showPasswords)
            Spacer(Modifier.height(8.dp))
            Field(confirmPassword, { confirmPassword = it }, "Confirm new password", password = true,
                showPassword = showPasswords)
            Spacer(Modifier.height(10.dp))
            OutlinedButton(
                onClick = {
                    vm.changePassword(currentPassword, newPassword, confirmPassword)
                    currentPassword = ""
                    newPassword = ""
                    confirmPassword = ""
                },
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(12.dp),
            ) { Text("Update password") }
        }
        SectionTitle("More features")
        SoftCard {
            OutlinedButton(onClick = { vm.navigate(Route.Challenges) }, modifier = Modifier.fillMaxWidth()) { Text("Daily challenges") }
            OutlinedButton(onClick = { vm.navigate(Route.Favorites) }, modifier = Modifier.fillMaxWidth()) { Text("Favourite strengths") }
            OutlinedButton(onClick = { vm.navigate(Route.Feedback) }, modifier = Modifier.fillMaxWidth()) { Text("Feedback") }
            OutlinedButton(onClick = { vm.navigate(Route.Settings) }, modifier = Modifier.fillMaxWidth()) { Text("Settings, reminders & backup") }
        }
        SectionTitle("Privacy & support")
        SoftCard {
            LabeledRow("Sign-in method", "Local salted PBKDF2 hash")
            Spacer(Modifier.height(6.dp))
            LabeledRow("Session", "Encrypted local session (auto-login)")
            Spacer(Modifier.height(6.dp))
            LabeledRow("Storage", "On-device Room database")
            Spacer(Modifier.height(12.dp))
            OutlinedButton(onClick = { vm.navigate(Route.Privacy) }, modifier = Modifier.fillMaxWidth()) { Text("Privacy & data controls") }
            OutlinedButton(onClick = { vm.navigate(Route.Help) }, modifier = Modifier.fillMaxWidth()) { Text("Help & FAQ") }
        }
        Button(
            onClick = { vm.logout() },
            modifier = Modifier.fillMaxWidth().height(50.dp),
            shape = RoundedCornerShape(14.dp),
            colors = ButtonDefaults.buttonColors(containerColor = AppColors.Blue),
        ) { Text("Log out", fontWeight = FontWeight.SemiBold) }
        if (!confirmDelete) {
            OutlinedButton(onClick = { confirmDelete = true }, modifier = Modifier.fillMaxWidth()) {
                Text("Delete account", color = AppColors.Error)
            }
        } else {
            SoftCard {
                Text("Delete your account and all saved data permanently?", fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(10.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedButton(onClick = { confirmDelete = false }, modifier = Modifier.weight(1f)) { Text("Cancel") }
                    Button(onClick = { vm.deleteAccount() }, modifier = Modifier.weight(1f),
                        colors = ButtonDefaults.buttonColors(containerColor = AppColors.Error)) { Text("Delete forever") }
                }
            }
        }
        Spacer(Modifier.height(20.dp))
    }
}

@Composable
fun PrivacyScreen(vm: MainViewModel) {
    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        TopBar("Privacy & Data", onBack = { vm.navigate(Route.Profile) })
        SoftCard {
            Text("Your data stays on your phone", fontSize = 17.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(8.dp))
            Text(
                "StrengthSpotter stores your profile, quiz results, activities, reflections and progress in a local Room database on this device. Nothing is uploaded to a server.",
                fontSize = 14.sp, lineHeight = 21.sp,
            )
        }
        SoftCard {
            Text("Passwords", fontSize = 16.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(6.dp))
            Text(
                "Passwords are never stored as plain text. Each account gets a random salt and a PBKDF2WithHmacSHA256 derived hash (120,000 iterations). Duplicate email addresses are rejected.",
                fontSize = 14.sp, lineHeight = 21.sp,
            )
        }
        SoftCard {
            Text("Your controls", fontSize = 16.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(6.dp))
            Text(
                "Edit your username, bio and daily goal in Profile. Delete individual reflections or saved activities at any time, or use Delete account in Profile to erase every record tied to your account.",
                fontSize = 14.sp, lineHeight = 21.sp,
            )
        }
        Spacer(Modifier.height(8.dp))
    }
}

@Composable
fun HelpScreen(vm: MainViewModel) {
    val faqs = listOf(
        "How is my Top 5 calculated?" to "Each of the 24 quiz questions offers four strength-based choices. Every choice awards 3 points to that strength; the five highest totals become your Top 5.",
        "How do daily prompts work?" to "Prompts rotate from a 30-prompt catalogue and prioritise your Top 5 strengths, with practical study, work and wellbeing suggestions.",
        "How do I track weekly progress?" to "Open Reflect to select the strengths you used this week, rate your mood and save notes. Progress shows 7-day and 4-week charts plus a streak and badges.",
        "Can I use the app offline?" to "Yes. The quiz, catalogue, database and charts all work completely offline on your device.",
        "How do I protect my account?" to "Choose a strong unique password with at least 8 characters, a letter and a number. Use Profile → Security to change it.",
    )
    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        TopBar("Help & FAQ", onBack = { vm.navigate(Route.Profile) })
        faqs.forEach { (q, a) ->
            SoftCard {
                Text(q, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = AppColors.Purple)
                Spacer(Modifier.height(6.dp))
                Text(a, fontSize = 13.sp, lineHeight = 20.sp)
            }
        }
        Spacer(Modifier.height(12.dp))
    }
}
