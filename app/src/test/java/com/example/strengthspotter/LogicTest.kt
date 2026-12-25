package com.example.strengthspotter

import com.example.strengthspotter.data.Catalog
import com.example.strengthspotter.domain.Logic
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.LocalDate

class LogicTest {
    @Test
    fun quizHasAtLeast20QuestionsAnd24Strengths() {
        assertTrue(Catalog.questions.size >= 20)
        assertEquals(24, Catalog.strengths.size)
        assertEquals(30, Catalog.prompts.size)
        assertEquals(12, Catalog.studyActivities.size)
        assertEquals(12, Catalog.workActivities.size)
        val ids = Catalog.strengths.map { it.id }.toSet()
        Catalog.questions.forEach { q ->
            val options = Logic.split(q.strengthIdsCsv)
            assertEquals(4, options.size)
            assertTrue(options.all { it in ids })
            assertEquals(options.size, Logic.split(q.optionsCsv).size)
        }
        Catalog.activities.forEach { assertTrue(it.strengthId in ids || it.strengthId == "communication" || it.strengthId == "problem-solving") }
    }

    @Test
    fun emailUsernameAndPasswordValidation() {
        assertNull(Logic.validateEmail("ada@example.com"))
        assertTrue(Logic.validateEmail("bad@email") != null)
        assertNull(Logic.validateUsername("Ada Lovelace"))
        assertTrue(Logic.validateUsername("ab") != null)
        assertNull(Logic.validatePassword("Strong123"))
        assertTrue(Logic.validatePassword("short") != null)
        assertTrue(Logic.validatePassword("lettersonly") != null)
    }

    @Test
    fun quizScoringProducesFiveTopStrengths() {
        val ordered = Catalog.strengths.map { it.id }
        val selections = List(Catalog.questions.size) { ordered[it % ordered.size] } +
            List(3) { ordered[0] } + List(2) { ordered[1] }
        val score = Logic.scoreQuiz(selections, ordered)
        assertEquals(5, score.topStrengthIds.size)
        assertEquals(12, score.scores[ordered[0]])
        assertEquals(9, score.scores[ordered[1]])
        assertEquals(ordered[0], score.topStrengthIds.first())
        assertEquals(5, score.topStrengthIds.distinct().size)
    }

    @Test
    fun mondayOfWeekAndStreakCalculation() {
        val wednesday = LocalDate.of(2026, 12, 23)
        assertEquals("2026-12-21", Logic.weekKey(wednesday))
        val dates = (0..5).map { Logic.dateKey(wednesday.minusDays(it.toLong())) }.toSet()
        assertEquals(6, Logic.streakOf(dates, wednesday))
        assertEquals(0, Logic.streakOf(setOf("2020-01-01"), wednesday))
    }

    @Test
    fun badgesRequireRealProgress() {
        val none = Logic.evaluateBadges(0, 0, 0, emptySet(), emptySet(), 0, 0, 0)
        assertTrue(none.isEmpty())
        val earned = Logic.evaluateBadges(
            quizCount = 3, completedActivities = 5, reflectionCount = 1,
            activeDates = (0..6).map { Logic.dateKey(LocalDate.now().minusDays(it.toLong())) }.toSet(),
            topStrengthIds = setOf("gratitude", "curiosity"),
            usedTopStrengthActivities = 3, goalHitDays = 3, distinctActivityKinds = 2,
        )
        assertEquals(8, earned.size)
    }
}
