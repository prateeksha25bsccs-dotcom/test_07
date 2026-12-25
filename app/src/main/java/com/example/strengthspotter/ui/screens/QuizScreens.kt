package com.example.strengthspotter.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.strengthspotter.data.Catalog
import com.example.strengthspotter.data.CharacterStrengthEntity
import com.example.strengthspotter.domain.Logic
import com.example.strengthspotter.ui.MainViewModel
import com.example.strengthspotter.ui.Route
import com.example.strengthspotter.ui.components.PrimaryButton
import com.example.strengthspotter.ui.components.ProgressBar
import com.example.strengthspotter.ui.components.SectionTitle
import com.example.strengthspotter.ui.components.SoftCard
import com.example.strengthspotter.ui.components.StrengthPill
import com.example.strengthspotter.ui.components.TopBar
import com.example.strengthspotter.ui.theme.AppColors
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

@Composable
fun QuizScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    val questions = state.catalog?.questions ?: emptyList()
    val index = state.quizIndex.coerceIn(0, (questions.size - 1).coerceAtLeast(0))
    val question = questions.getOrNull(index)
    val selected = state.quizAnswers.getOrNull(index)
    val options = question?.optionsCsv?.let { Logic.split(it) } ?: emptyList()
    val strengthIds = question?.strengthIdsCsv?.let { Logic.split(it) } ?: emptyList()
    val strengthNames = state.catalog?.strengths?.associateBy { it.id } ?: emptyMap()

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        TopBar("Strengths Quiz ${index + 1}/${questions.size}", onBack = { vm.navigate(Route.Home) })
        ProgressBar((index + 1).toFloat() / questions.size.coerceAtLeast(1).toFloat())
        Text(
            "Choose the statement that sounds most like you.",
            color = AppColors.Muted, fontSize = 13.sp,
        )
        if (question == null) {
            Text("Quiz is loading…", color = AppColors.Muted)
        } else {
            Text(question.prompt, fontSize = 20.sp, fontWeight = FontWeight.Bold, lineHeight = 27.sp)
            Spacer(Modifier.height(4.dp))
            options.forEachIndexed { i, option ->
                val isSelected = selected == strengthIds.getOrNull(i)
                Card(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { vm.selectQuizOption(strengthIds[i]) },
                    shape = RoundedCornerShape(16.dp),
                    colors = CardDefaults.cardColors(
                        containerColor = if (isSelected) AppColors.PurpleSoft else Color.White,
                    ),
                    border = androidx.compose.foundation.BorderStroke(
                        if (isSelected) 2.dp else 1.dp,
                        if (isSelected) AppColors.Purple else AppColors.Line,
                    ),
                ) {
                    Row(
                        modifier = Modifier.fillMaxWidth().padding(16.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Box(
                            Modifier.size(26.dp).background(
                                if (isSelected) AppColors.Purple else AppColors.Line,
                                RoundedCornerShape(8.dp),
                            ),
                            contentAlignment = Alignment.Center,
                        ) {
                            Text(
                                ('A' + i).toString(),
                                color = if (isSelected) Color.White else AppColors.Muted,
                                fontSize = 12.sp, fontWeight = FontWeight.Bold,
                            )
                        }
                        Spacer(Modifier.padding(12.dp))
                        Text(
                            option,
                            fontSize = 14.sp,
                            fontWeight = if (isSelected) FontWeight.SemiBold else FontWeight.Normal,
                            modifier = Modifier.weight(1f),
                        )
                    }
                }
            }
            Spacer(Modifier.height(10.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                OutlinedButton(
                    onClick = { vm.previousQuizQuestion() },
                    enabled = index > 0,
                    modifier = Modifier.weight(1f).height(50.dp),
                    shape = RoundedCornerShape(14.dp),
                ) { Text("Previous") }
                Button(
                    onClick = { vm.nextQuizQuestion() },
                    enabled = selected != null,
                    modifier = Modifier.weight(1.3f).height(50.dp),
                    shape = RoundedCornerShape(14.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = AppColors.Purple),
                ) {
                    Text(if (index == questions.size - 1) "See my Top 5" else "Next")
                }
            }
            Text(
                "Selected: ${strengthNames[selected]?.name ?: "—"}",
                color = AppColors.Muted, fontSize = 12.sp,
            )
        }
        Spacer(Modifier.height(16.dp))
    }
}

@Composable
fun ResultsScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    val data = state.userData
    val strengths = state.catalog?.strengths?.associateBy { it.id } ?: emptyMap()
    val latest = data?.quizResults?.firstOrNull()
    val topIds = latest?.let { Logic.split(it.topStrengthIdsCsv) } ?: emptyList()
    val scores = latest?.let { parseScores(it.scoresCsv) } ?: emptyMap()
    val dateFmt = SimpleDateFormat("dd MMM yyyy, hh:mm a", Locale.getDefault())

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        TopBar("Your Top 5 Strengths", onBack = { vm.navigate(Route.Home) })
        if (latest == null) {
            SoftCard {
                Text("No quiz results yet. Take the 24-question quiz to discover your Top 5 strengths.")
                Spacer(Modifier.height(12.dp))
                PrimaryButton("Start the quiz", { vm.startQuiz() })
            }
        } else {
            SoftCard(gradient = true) {
                Text("Completed ${dateFmt.format(Date(latest.takenAt))}", fontSize = 12.sp, color = AppColors.PurpleDark)
                Spacer(Modifier.height(6.dp))
                Text("These are the character strengths that show up most strongly in your answers.", fontSize = 14.sp)
            }
            topIds.forEachIndexed { rank, id ->
                val strength = strengths[id]
                Card(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { vm.navigate(Route.StrengthDetail(id)) },
                    shape = RoundedCornerShape(18.dp),
                    colors = CardDefaults.cardColors(containerColor = Color.White),
                    border = androidx.compose.foundation.BorderStroke(1.dp, AppColors.Line),
                ) {
                    Row(
                        Modifier.fillMaxWidth().padding(16.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Box(
                            Modifier.size(40.dp).background(AppColors.HeroGradient, RoundedCornerShape(12.dp)),
                            contentAlignment = Alignment.Center,
                        ) {
                            Text("${rank + 1}", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 17.sp)
                        }
                        Spacer(Modifier.padding(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(strength?.name ?: id, fontSize = 16.sp, fontWeight = FontWeight.Bold)
                            Text(strength?.category ?: "", fontSize = 12.sp, color = AppColors.Muted)
                            Spacer(Modifier.height(4.dp))
                            Text("Score: ${scores[id] ?: 0} pts", fontSize = 12.sp, color = AppColors.Purple, fontWeight = FontWeight.SemiBold)
                        }
                        Text("View →", color = AppColors.Purple, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                    }
                }
            }
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                PrimaryButton("Retake quiz", { vm.startQuiz() }, Modifier.weight(1f))
            }
            SectionTitle("Saved quiz history (${data?.quizResults?.size ?: 0})")
            data?.quizResults?.forEach { result ->
                SoftCard {
                    Text(dateFmt.format(Date(result.takenAt)), fontWeight = FontWeight.SemiBold, fontSize = 13.sp)
                    Spacer(Modifier.height(6.dp))
                    Text(
                        Logic.split(result.topStrengthIdsCsv).mapNotNull { strengths[it]?.name }.joinToString(" · "),
                        fontSize = 13.sp, color = AppColors.Muted,
                    )
                }
            }
        }
        Spacer(Modifier.height(12.dp))
    }
}

private fun parseScores(csv: String): Map<String, Int> =
    Logic.split(csv).associate { entry ->
        val parts = entry.split(":")
        (parts.firstOrNull() ?: "") to (parts.getOrNull(1)?.toIntOrNull() ?: 0)
    }

@Composable
fun LibraryScreen(vm: MainViewModel) {
    var query by remember { mutableStateOf("") }
    var category by remember { mutableStateOf("All") }
    val strengths = vm.uiState.value.catalog?.strengths ?: emptyList()
    val filtered = strengths.filter { s ->
        (category == "All" || s.category == category) &&
            (query.isBlank() || listOf(s.name, s.category, s.meaning, s.studyApplication, s.workApplication)
                .any { it.contains(query.trim(), ignoreCase = true) })
    }

    Column(Modifier.fillMaxSize()) {
        TopBar("Strength Library ${strengths.size}", onBack = { vm.navigate(Route.Home) })
        Column(Modifier.padding(horizontal = 18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            OutlinedTextField(
                value = query, onValueChange = { query = it },
                placeholder = { Text("Search strengths, descriptions or tips…") },
                leadingIcon = { Icon(Icons.Default.Search, contentDescription = null, tint = AppColors.Muted) },
                shape = RoundedCornerShape(14.dp),
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
            )
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                val chips = listOf("All") + Catalog.categories
                androidx.compose.foundation.lazy.LazyRow(
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    modifier = Modifier.weight(1f),
                ) {
                    items(chips) { chip ->
                        StrengthPill(chip, if (chip == category) AppColors.Purple else AppColors.Muted) { category = chip }
                    }
                }
            }
            Text("${filtered.size} strengths", color = AppColors.Muted, fontSize = 12.sp)
        }
        LazyColumn(
            modifier = Modifier.fillMaxSize().padding(horizontal = 18.dp, vertical = 10.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp),
        ) {
            items(filtered, key = { it.id }) { strength ->
                StrengthRow(strength) { vm.navigate(Route.StrengthDetail(strength.id)) }
            }
        }
    }
}

@Composable
private fun StrengthRow(strength: CharacterStrengthEntity, onClick: () -> Unit) {
    Card(
        modifier = Modifier.fillMaxWidth().clickable(onClick = onClick),
        shape = RoundedCornerShape(16.dp),
        colors = CardDefaults.cardColors(containerColor = Color.White),
        border = androidx.compose.foundation.BorderStroke(1.dp, AppColors.Line),
    ) {
        Column(Modifier.fillMaxWidth().padding(16.dp)) {
            Text(strength.name, fontSize = 16.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(4.dp))
            StrengthPill(strength.category, AppColors.Blue)
            Spacer(Modifier.height(8.dp))
            Text(strength.meaning, fontSize = 13.sp, color = AppColors.Muted, lineHeight = 19.sp)
        }
    }
}

@Composable
fun StrengthDetailScreen(strengthId: String, vm: MainViewModel) {
    val strength = vm.uiState.value.catalog?.strengths?.firstOrNull { it.id == strengthId }
    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        TopBar(strength?.name ?: "Strength", onBack = { vm.navigate(Route.Library) })
        if (strength == null) {
            Text("Strength not found.", color = AppColors.Muted)
        } else {
            val isFav = vm.uiState.value.userData?.favorites?.any { it.strengthId == strength.id } == true
            SoftCard(gradient = true) {
                StrengthPill(strength.category, AppColors.Purple)
                Spacer(Modifier.height(10.dp))
                Text(strength.meaning, fontSize = 16.sp, fontWeight = FontWeight.SemiBold, lineHeight = 23.sp)
                Spacer(Modifier.height(10.dp))
                Row {
                    OutlinedButton(onClick = { vm.toggleFavorite(strength.id) }) { Text(if (isFav) "? Favourite" else "? Add to favourites") }
                }
            }
            DetailBlock("What it means", strength.meaning)
            DetailBlock("Why it helps", strength.benefits)
            DetailBlock("Real-life example", strength.example)
            DetailBlock("Use it while studying", strength.studyApplication)
            DetailBlock("Use it at work", strength.workApplication)
            DetailBlock("Improvement suggestion", strength.improvementSuggestion.ifBlank { com.example.strengthspotter.data.Catalog.improvementSuggestions[strength.id] ?: "Practice this strength in one small action today." })
            Spacer(Modifier.height(8.dp))
            PrimaryButton("Back to library", { vm.navigate(Route.Library) })
            Spacer(Modifier.height(12.dp))
        }
    }
}

@Composable
private fun DetailBlock(title: String, body: String) {
    SoftCard {
        Text(title, fontSize = 15.sp, fontWeight = FontWeight.Bold, color = AppColors.Purple)
        Spacer(Modifier.height(6.dp))
        Text(body, fontSize = 14.sp, lineHeight = 21.sp)
    }
}
