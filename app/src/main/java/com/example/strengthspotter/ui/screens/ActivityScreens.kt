package com.example.strengthspotter.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Tab
import androidx.compose.material3.TabRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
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
import com.example.strengthspotter.data.ActivityEntity
import com.example.strengthspotter.domain.Logic
import com.example.strengthspotter.ui.MainViewModel
import com.example.strengthspotter.ui.Route
import com.example.strengthspotter.ui.components.ProgressBar
import com.example.strengthspotter.ui.components.SectionTitle
import com.example.strengthspotter.ui.components.SoftCard
import com.example.strengthspotter.ui.components.StrengthPill
import com.example.strengthspotter.ui.components.TopBar
import com.example.strengthspotter.ui.theme.AppColors
import java.time.LocalDate

@Composable
fun ActivitiesScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    var tab by remember(state.activityTab) { mutableIntStateOf(state.activityTab) }
    var query by remember { mutableStateOf("") }
    var strengthFilter by remember { mutableStateOf("All") }
    val catalog = state.catalog
    val all = catalog?.activities ?: emptyList()
    val saved = state.userData?.savedActivities ?: emptyList()
    val strengths = catalog?.strengths?.associateBy { it.id } ?: emptyMap()
    val savedIds = saved.map { it.activityId }.toSet()
    val completedIds = saved.filter { it.completedOn != null }.map { it.activityId }.toSet()
    val tabs = listOf("Study", "Work", "My Plan (${saved.size})")
    val visible = when (tab) {
        0 -> all.filter { it.kind == "study" }
        1 -> all.filter { it.kind == "work" }
        else -> emptyList()
    }.filter { activity ->
        (strengthFilter == "All" || activity.strengthId == strengthFilter) &&
            (query.isBlank() || "${activity.title} ${activity.description} ${activity.focusArea}"
                .contains(query.trim(), ignoreCase = true))
    }

    Column(Modifier.fillMaxSize()) {
        TopBar("Strength Activities", onBack = { vm.navigate(Route.Home) })
        TabRow(selectedTabIndex = tab, containerColor = Color.White, contentColor = AppColors.Purple) {
            tabs.forEachIndexed { i, title ->
                Tab(selected = tab == i, onClick = { tab = i }, text = { Text(title) })
            }
        }
        if (tab < 2) {
            Column(Modifier.padding(horizontal = 16.dp, vertical = 10.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedTextField(
                    value = query, onValueChange = { query = it },
                    placeholder = { Text("Search activities or focus areas…") },
                    shape = RoundedCornerShape(12.dp), modifier = Modifier.fillMaxWidth(), singleLine = true,
                )
                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    item {
                        StrengthPill("All", if (strengthFilter == "All") AppColors.Purple else AppColors.Muted) {
                            strengthFilter = "All"
                        }
                    }
                    val topIds = state.userData?.quizResults?.firstOrNull()?.topStrengthIdsCsv?.let { Logic.split(it) } ?: emptyList()
                    val filterIds = (topIds + visible.map { it.strengthId }).distinct().take(10)
                    items(filterIds) { id ->
                        StrengthPill(
                            strengths[id]?.name ?: id,
                            if (strengthFilter == id) AppColors.Purple else AppColors.Blue,
                        ) { strengthFilter = id }
                    }
                }
            }
        }
        LazyColumn(
            modifier = Modifier.fillMaxSize().padding(horizontal = 16.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp),
        ) {
            if (tab < 2) {
                items(visible, key = { it.id }) { activity ->
                    ActivityCard(
                        activity = activity,
                        strengthName = strengths[activity.strengthId]?.name ?: activity.strengthId,
                        saved = savedIds.contains(activity.id),
                        completed = completedIds.contains(activity.id),
                        onSave = { vm.saveActivity(activity.id) },
                        onOpenStrength = { vm.navigate(Route.StrengthDetail(activity.strengthId)) },
                    )
                }
                if (visible.isEmpty()) item { Text("No activities match your filter.", color = AppColors.Muted) }
            } else {
                if (saved.isEmpty()) {
                    item {
                        SoftCard {
                            Text("Your plan is empty", fontWeight = FontWeight.Bold)
                            Spacer(Modifier.height(6.dp))
                            Text("Save a study or work activity to build your personal action plan.", color = AppColors.Muted)
                        }
                    }
                }
                items(saved, key = { it.id }) { item ->
                    val isDoneToday = item.completedOn == Logic.dateKey()
                    SoftCard {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Column(Modifier.weight(1f)) {
                                Text(item.title, fontWeight = FontWeight.Bold)
                                Spacer(Modifier.height(4.dp))
                                Text(
                                    "${item.kind.replaceFirstChar { it.uppercase() }} · ${strengths[item.strengthId]?.name ?: item.strengthId}",
                                    fontSize = 12.sp, color = AppColors.Muted,
                                )
                                if (item.completedOn != null) {
                                    Text("Completed ${item.completedOn}", fontSize = 12.sp, color = AppColors.Success)
                                }
                            }
                            IconButton(onClick = { vm.removeSavedActivity(item.id) }) {
                                Icon(Icons.Default.Delete, contentDescription = "Remove", tint = AppColors.Muted)
                            }
                        }
                        Spacer(Modifier.height(10.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Button(
                                onClick = { vm.completeActivity(item.id) },
                                enabled = !isDoneToday,
                                modifier = Modifier.weight(1f).height(42.dp),
                                shape = RoundedCornerShape(12.dp),
                                colors = ButtonDefaults.buttonColors(
                                    containerColor = if (isDoneToday) AppColors.Line else AppColors.Purple,
                                ),
                            ) { Text(if (isDoneToday) "Done today ✓" else "Mark complete", fontSize = 13.sp) }
                        }
                    }
                }
            }
            item { Spacer(Modifier.height(16.dp)) }
        }
    }
}

@Composable
private fun ActivityCard(
    activity: ActivityEntity, strengthName: String, saved: Boolean, completed: Boolean,
    onSave: () -> Unit, onOpenStrength: () -> Unit,
) {
    var expanded by remember { mutableStateOf(false) }
    SoftCard {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text(activity.title, fontSize = 16.sp, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(4.dp))
                Text(activity.description, fontSize = 13.sp, color = AppColors.Muted, lineHeight = 19.sp)
            }
        }
        Spacer(Modifier.height(10.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            StrengthPill(activity.focusArea, AppColors.Blue)
            StrengthPill(strengthName, AppColors.Purple, onOpenStrength)
            StrengthPill("${activity.durationMinutes} min", AppColors.Success)
            if (completed) StrengthPill("Completed ✓", AppColors.Success)
        }
        Spacer(Modifier.height(12.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            OutlinedButton(onClick = { expanded = !expanded }, modifier = Modifier.weight(1f), shape = RoundedCornerShape(12.dp)) {
                Text(if (expanded) "Hide steps" else "View steps")
            }
            Button(
                onClick = onSave,
                enabled = !saved,
                modifier = Modifier.weight(1f),
                shape = RoundedCornerShape(12.dp),
                colors = ButtonDefaults.buttonColors(containerColor = AppColors.Purple),
            ) { Text(if (saved) "Saved ✓" else "Save to plan") }
        }
        if (expanded) {
            Spacer(Modifier.height(12.dp))
            Logic.split(activity.stepsCsv).forEachIndexed { i, step ->
                Row(Modifier.padding(vertical = 3.dp)) {
                    Text("${i + 1}. ", fontWeight = FontWeight.Bold, color = AppColors.Purple, fontSize = 13.sp)
                    Text(step, fontSize = 13.sp, modifier = Modifier.weight(1f))
                }
            }
        }
    }
}

@Composable
fun ReflectScreen(vm: MainViewModel) {
    val state = vm.uiState.value
    val data = state.userData
    val strengths = state.catalog?.strengths ?: emptyList()
    val strengthById = strengths.associateBy { it.id }
    val latest = data?.reflections?.firstOrNull()
    var selected by remember(latest?.id) {
        mutableStateOf(latest?.strengthIdsCsv?.let { Logic.split(it) }?.toSet() ?: emptySet())
    }
    var mood by remember(latest?.id) { mutableIntStateOf(latest?.mood ?: 4) }
    var highlight by remember(latest?.id) { mutableStateOf(latest?.highlight ?: "") }
    var lesson by remember(latest?.id) { mutableStateOf(latest?.lesson ?: "") }
    var weekOffset by remember { mutableIntStateOf(0) }
    val weekKey = Logic.weekKey(LocalDate.now().minusWeeks(weekOffset.toLong()))

    val completed = data?.savedActivities?.filter { it.completedOn != null } ?: emptyList()
    val usedCounts = (completed.mapNotNull { it.completedOn } +
        (data?.reflections?.filter { it.weekStart == weekKey }?.flatMap { Logic.split(it.strengthIdsCsv) } ?: emptyList()))
        .groupingBy { it }.eachCount()
    val usageByStrength = (selected + usedCounts.keys).map { id ->
        id to (usedCounts[id] ?: 0) + (if (id in selected && data?.reflections?.any { it.weekStart == weekKey } == false) 1 else 0)
    }.sortedByDescending { it.second }.take(6)
    val maxUsage = usageByStrength.maxOfOrNull { it.second }?.coerceAtLeast(1) ?: 1

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(horizontal = 18.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp),
    ) {
        TopBar("Weekly Reflection", onBack = { vm.navigate(Route.Home) })
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp), verticalAlignment = Alignment.CenterVertically) {
            OutlinedButton(onClick = { weekOffset = (weekOffset + 1).coerceAtMost(8) }, shape = RoundedCornerShape(10.dp)) { Text("← Prev") }
            Text("Week of $weekKey", fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
            OutlinedButton(onClick = { weekOffset = (weekOffset - 1).coerceAtLeast(0) }, enabled = weekOffset > 0, shape = RoundedCornerShape(10.dp)) { Text("Next →") }
        }

        SoftCard(gradient = true) {
            Text("Which strengths did you use most this week?", fontSize = 16.sp, fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(6.dp))
            Text("Tap every strength you put into action in study, work or daily life.", fontSize = 13.sp, color = AppColors.Muted)
            Spacer(Modifier.height(12.dp))
            (strengths.take(12)).chunked(2).forEach { pair ->
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth().padding(bottom = 8.dp)) {
                    pair.forEach { s ->
                        StrengthPill(
                            s.name,
                            if (s.id in selected) AppColors.Purple else AppColors.Muted,
                        ) {
                            selected = if (s.id in selected) selected - s.id else selected + s.id
                        }
                    }
                }
            }
            Text("All 24: ${selected.size} selected", fontSize = 12.sp, color = AppColors.Muted)
            Row(
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                modifier = Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),
            ) {
                strengths.drop(12).forEach { s ->
                    StrengthPill(s.name, if (s.id in selected) AppColors.Purple else AppColors.Muted) {
                        selected = if (s.id in selected) selected - s.id else selected + s.id
                    }
                }
            }
        }

        SoftCard {
            Text("How did your week feel?", fontWeight = FontWeight.Bold)
            Spacer(Modifier.height(8.dp))
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                (1..5).forEach { score ->
                    Button(
                        onClick = { mood = score },
                        modifier = Modifier.weight(1f).height(42.dp),
                        shape = RoundedCornerShape(10.dp),
                        colors = ButtonDefaults.buttonColors(
                            containerColor = if (mood == score) AppColors.Purple else AppColors.PurpleSoft,
                            contentColor = if (mood == score) Color.White else AppColors.PurpleDark,
                        ),
                    ) { Text(score.toString()) }
                }
            }
            Spacer(Modifier.height(12.dp))
            OutlinedTextField(
                value = highlight, onValueChange = { highlight = it },
                label = { Text("One moment you are proud of") },
                modifier = Modifier.fillMaxWidth(), minLines = 2, shape = RoundedCornerShape(12.dp),
            )
            Spacer(Modifier.height(10.dp))
            OutlinedTextField(
                value = lesson, onValueChange = { lesson = it },
                label = { Text("What would you try differently next week?") },
                modifier = Modifier.fillMaxWidth(), minLines = 2, shape = RoundedCornerShape(12.dp),
            )
            Spacer(Modifier.height(12.dp))
            Button(
                onClick = { vm.saveReflection(weekKey, selected.toList(), mood, highlight, lesson) },
                modifier = Modifier.fillMaxWidth().height(48.dp),
                shape = RoundedCornerShape(14.dp),
                colors = ButtonDefaults.buttonColors(containerColor = AppColors.Purple),
            ) { Text("Save weekly reflection") }
        }

        SectionTitle("Strengths used most this week")
        SoftCard {
            if (usageByStrength.isEmpty()) {
                Text("Select strengths above or complete activities to see your weekly pattern.", color = AppColors.Muted)
            } else {
                usageByStrength.forEach { (id, count) ->
                    Text(
                        "${strengthById[id]?.name ?: id}  ·  $count",
                        fontSize = 13.sp, fontWeight = FontWeight.SemiBold,
                    )
                    Spacer(Modifier.height(4.dp))
                    ProgressBar(count.toFloat() / maxUsage.toFloat(), color = AppColors.Blue)
                    Spacer(Modifier.height(8.dp))
                }
            }
        }

        SectionTitle("Saved reflections (${data?.reflections?.size ?: 0})")
        data?.reflections?.forEach { entry ->
            SoftCard {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text("Week of ${entry.weekStart} · Mood ${entry.mood}/5", fontWeight = FontWeight.Bold)
                        Spacer(Modifier.height(6.dp))
                        Text("Strengths: ${Logic.split(entry.strengthIdsCsv).mapNotNull { strengthById[it]?.name }.joinToString(", ")}",
                            fontSize = 13.sp, color = AppColors.Purple)
                        if (entry.highlight.isNotBlank()) {
                            Spacer(Modifier.height(6.dp))
                            Text("Highlight: ${entry.highlight}", fontSize = 13.sp)
                        }
                        if (entry.lesson.isNotBlank()) {
                            Spacer(Modifier.height(4.dp))
                            Text("Next week: ${entry.lesson}", fontSize = 13.sp, color = AppColors.Muted)
                        }
                    }
                    IconButton(onClick = { vm.deleteReflection(entry.id) }) {
                        Icon(Icons.Default.Delete, contentDescription = "Delete reflection", tint = AppColors.Muted)
                    }
                }
            }
        }
        Spacer(Modifier.height(12.dp))
    }
}
