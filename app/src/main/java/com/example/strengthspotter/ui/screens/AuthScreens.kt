package com.example.strengthspotter.ui.screens

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.infiniteRepeatable
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.scale
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.strengthspotter.ui.MainViewModel
import com.example.strengthspotter.ui.Route
import com.example.strengthspotter.ui.components.BrandMark
import com.example.strengthspotter.ui.components.Field
import com.example.strengthspotter.ui.components.PrimaryButton
import com.example.strengthspotter.ui.components.SecondaryButton
import com.example.strengthspotter.ui.theme.AppColors
import com.example.strengthspotter.ui.theme.HeroBackground
import kotlinx.coroutines.delay

@Composable
fun SplashScreen(vm: MainViewModel) {
    var start by remember { mutableStateOf(false) }
    LaunchedEffect(Unit) {
        start = true
        delay(2000)
        vm.onSplashFinished()
    }
    val scale by animateFloatAsState(
        targetValue = if (start) 1f else 0.55f,
        animationSpec = tween(700, easing = FastOutSlowInEasing), label = "logoScale",
    )
    val alpha by animateFloatAsState(
        targetValue = if (start) 1f else 0f,
        animationSpec = tween(700), label = "logoAlpha",
    )
    val pulse by animateFloatAsState(
        targetValue = if (start) 1.06f else 1f,
        animationSpec = infiniteRepeatable(tween(1200, easing = FastOutSlowInEasing)), label = "pulse",
    )
    HeroBackground(Modifier.fillMaxSize()) {
        Column(
            modifier = Modifier.fillMaxSize().padding(32.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center,
        ) {
            Box(Modifier.size(136.dp).alpha(alpha).scale(scale * pulse)) {
                Box(
                    Modifier.fillMaxSize().background(Color.White.copy(alpha = 0.16f), CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    BrandMark(size = 96)
                }
            }
            Spacer(Modifier.height(28.dp))
            Text(
                "StrengthSpotter", color = Color.White, fontSize = 34.sp,
                fontWeight = FontWeight.ExtraBold, modifier = Modifier.alpha(alpha),
            )
            Spacer(Modifier.height(8.dp))
            Text(
                "Discover your strengths. Use them every day.", color = Color.White.copy(alpha = 0.9f),
                fontSize = 15.sp, textAlign = TextAlign.Center, modifier = Modifier.alpha(alpha),
            )
            Spacer(Modifier.height(40.dp))
            androidx.compose.material3.CircularProgressIndicator(
                color = Color.White, modifier = Modifier.size(24.dp), strokeWidth = 2.dp,
            )
        }
    }
}

@Composable
fun WelcomeScreen(vm: MainViewModel) {
    HeroBackground(Modifier.fillMaxSize()) {
        Column(
            modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(28.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.Center,
        ) {
            Spacer(Modifier.height(32.dp))
            BrandMark(size = 96)
            Spacer(Modifier.height(24.dp))
            Text("StrengthSpotter", color = Color.White, fontSize = 34.sp, fontWeight = FontWeight.ExtraBold)
            Spacer(Modifier.height(8.dp))
            Text(
                "A character-strengths companion built on positive psychology.",
                color = Color.White.copy(alpha = 0.92f), fontSize = 16.sp, textAlign = TextAlign.Center,
            )
            Spacer(Modifier.height(32.dp))
            FeatureLine("Take a 24-question strengths quiz and meet your Top 5")
            FeatureLine("Get daily prompts tailored to study and work")
            FeatureLine("Reflect weekly and watch your progress grow")
            Spacer(Modifier.height(40.dp))
            PrimaryButton(
                "Get started",
                onClick = { vm.navigate(Route.Register) },
                modifier = Modifier.background(Color.Transparent),
            )
            Spacer(Modifier.height(12.dp))
            androidx.compose.material3.Button(
                onClick = { vm.navigate(Route.Login) },
                modifier = Modifier.fillMaxWidth().height(52.dp),
                shape = androidx.compose.foundation.shape.RoundedCornerShape(16.dp),
                colors = androidx.compose.material3.ButtonDefaults.buttonColors(
                    containerColor = Color.White, contentColor = AppColors.PurpleDark,
                ),
            ) { Text("I already have an account", fontWeight = FontWeight.SemiBold) }
            Spacer(Modifier.height(24.dp))
        }
    }
}

@Composable
private fun FeatureLine(text: String) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(vertical = 6.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            Modifier.size(10.dp).background(Color.White, CircleShape),
        )
        Spacer(Modifier.width12())
        Text(text, color = Color.White, fontSize = 14.sp)
    }
}

private fun Modifier.width12() = padding(start = 12.dp)

@Composable
fun RegisterScreen(vm: MainViewModel) {
    var username by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var confirm by remember { mutableStateOf("") }
    var showPass by remember { mutableStateOf(false) }
    var showConfirm by remember { mutableStateOf(false) }
    val busy = vm.uiState.value.busy

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Spacer(Modifier.height(12.dp))
        BrandMark(size = 56)
        Text("Create your account", fontSize = 28.sp, fontWeight = FontWeight.ExtraBold)
        Text("Your account and progress stay securely on this device.", color = AppColors.Muted, fontSize = 14.sp)
        Spacer(Modifier.height(8.dp))
        Field(username, { username = it }, "Username")
        Field(email, { email = it }, "Email", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email))
        Field(password, { password = it }, "Password", password = true, showPassword = showPass,
            onTogglePassword = { showPass = !showPass })
        Field(confirm, { confirm = it }, "Confirm password", password = true, showPassword = showConfirm,
            onTogglePassword = { showConfirm = !showConfirm })
        Text("Use at least 8 characters with a letter and a number.", color = AppColors.Muted, fontSize = 12.sp)
        Spacer(Modifier.height(6.dp))
        PrimaryButton("Create account", { vm.register(username, email, password, confirm) }, enabled = !busy)
        androidx.compose.material3.TextButton(onClick = { vm.navigate(Route.Login) }) {
            Text("Already registered? Sign in", color = AppColors.Purple)
        }
    }
}

@Composable
fun LoginScreen(vm: MainViewModel) {
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var showPass by remember { mutableStateOf(false) }
    val busy = vm.uiState.value.busy

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(24.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        Spacer(Modifier.height(28.dp))
        BrandMark(size = 56)
        Text("Welcome back", fontSize = 28.sp, fontWeight = FontWeight.ExtraBold)
        Text("Sign in with your StrengthSpotter account.", color = AppColors.Muted, fontSize = 14.sp)
        Spacer(Modifier.height(8.dp))
        Field(email, { email = it }, "Email", keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email))
        Field(password, { password = it }, "Password", password = true, showPassword = showPass,
            onTogglePassword = { showPass = !showPass })
        Spacer(Modifier.height(6.dp))
        PrimaryButton("Sign in", { vm.login(email, password) }, enabled = !busy)
        SecondaryButton("Create a new account", { vm.navigate(Route.Register) })
        Spacer(Modifier.height(8.dp))
        var showReset by remember { mutableStateOf(false) }
        var resetUser by remember { mutableStateOf("") }
        var resetPass by remember { mutableStateOf("") }
        var resetConfirm by remember { mutableStateOf("") }
        androidx.compose.material3.TextButton(onClick = { showReset = !showReset }) { Text(if (showReset) "Hide password reset" else "Forgot password? Reset it") }
        if (showReset) {
            Field(resetUser, { resetUser = it }, "Username (for recovery)")
            Field(resetPass, { resetPass = it }, "New password", password = true, showPassword = showPass, onTogglePassword = { showPass = !showPass })
            Field(resetConfirm, { resetConfirm = it }, "Confirm new password", password = true, showPassword = showPass)
            SecondaryButton("Reset password", { vm.resetPassword(email, resetUser, resetPass, resetConfirm) { ok -> if (ok) showReset = false } })
        }
        Spacer(Modifier.height(12.dp))
        Text(
            "Passwords are salted and hashed with PBKDF2 before storage. Session is remembered securely on this device.",
            color = AppColors.Muted, fontSize = 12.sp, textAlign = TextAlign.Center,
            modifier = Modifier.fillMaxWidth(),
        )
    }
}
