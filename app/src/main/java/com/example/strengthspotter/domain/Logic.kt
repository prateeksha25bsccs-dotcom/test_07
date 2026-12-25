package com.example.strengthspotter.domain

import java.time.DayOfWeek
import java.time.LocalDate
import java.time.format.DateTimeFormatter

object Logic {
    private val emailRegex = Regex("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")
    private val usernameRegex = Regex("^[A-Za-z0-9 _.-]{3,30}$")
    val dateFormat: DateTimeFormatter = DateTimeFormatter.ofPattern("yyyy-MM-dd")

    fun validateEmail(email: String): String? = when {
        email.isBlank() -> "Email is required"
        !emailRegex.matches(email.trim()) -> "Enter a valid email address"
        else -> null
    }

    fun validateUsername(username: String): String? = when {
        username.isBlank() -> "Username is required"
        !usernameRegex.matches(username.trim()) -> "Username must be 3-30 letters, numbers, spaces, . _ or -"
        else -> null
    }

    fun validatePassword(password: String): String? = when {
        password.length < 8 -> "Password must be at least 8 characters"
        !password.any { it.isLetter() } -> "Password needs at least one letter"
        !password.any { it.isDigit() } -> "Password needs at least one number"
        else -> null
    }

    /** Each selected option awards 3 points to its mapped strength; ties use catalogue order. */
    fun scoreQuiz(
        selectedStrengthIds: List<String>,
        orderedStrengthIds: List<String>,
    ): QuizScore {
        val scores = LinkedHashMap<String, Int>()
        for (id in orderedStrengthIds) scores.putIfAbsent(id, 0)
        for (id in selectedStrengthIds) scores[id] = (scores[id] ?: 0) + 3
        val top = scores.entries
            .sortedWith(compareByDescending<Map.Entry<String, Int>> { it.value }
                .thenBy { orderedStrengthIds.indexOf(it.key) })
            .take(5)
            .map { it.key }
        return QuizScore(top, scores)
    }

    fun mondayOf(date: LocalDate = LocalDate.now()): LocalDate {
        var d = date
        while (d.dayOfWeek != DayOfWeek.MONDAY) d = d.minusDays(1)
        return d
    }

    fun weekKey(date: LocalDate = LocalDate.now()): String = mondayOf(date).format(dateFormat)
    fun dateKey(date: LocalDate = LocalDate.now()): String = date.format(dateFormat)

    /** Consecutive active days ending today or yesterday. */
    fun streakOf(activeDates: Set<String>, today: LocalDate = LocalDate.now()): Int {
        if (activeDates.isEmpty()) return 0
        var cursor = today
        if (!activeDates.contains(cursor.format(dateFormat))) {
            cursor = cursor.minusDays(1)
            if (!activeDates.contains(cursor.format(dateFormat))) return 0
        }
        var streak = 0
        while (activeDates.contains(cursor.format(dateFormat))) {
            streak++
            cursor = cursor.minusDays(1)
        }
        return streak
    }

    fun evaluateBadges(
        quizCount: Int,
        completedActivities: Int,
        reflectionCount: Int,
        activeDates: Set<String>,
        topStrengthIds: Set<String>,
        usedTopStrengthActivities: Int,
        goalHitDays: Int,
        distinctActivityKinds: Int,
    ): Set<String> {
        val earned = mutableSetOf<String>()
        if (quizCount >= 1) earned += "first_quiz"
        if (completedActivities >= 5) earned += "five_activities"
        if (reflectionCount >= 1) earned += "weekly_reflection"
        if (streakOf(activeDates) >= 7) earned += "seven_day_streak"
        if (distinctActivityKinds >= 2) earned += "balanced_builder"
        if (topStrengthIds.isNotEmpty() && usedTopStrengthActivities >= 3) earned += "top_strength_user"
        if (goalHitDays >= 3) earned += "goal_crusher"
        if (quizCount >= 3) earned += "persistent_learner"
        return earned
    }

    fun split(s: String): List<String> = s.split("|").filter { it.isNotBlank() }
    fun join(items: Iterable<String>): String = items.joinToString("|")
}

data class QuizScore(val topStrengthIds: List<String>, val scores: Map<String, Int>)
