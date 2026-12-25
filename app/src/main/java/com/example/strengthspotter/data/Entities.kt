package com.example.strengthspotter.data

import androidx.room.Entity
import androidx.room.Index
import androidx.room.PrimaryKey

/** Account credentials. Passwords are NEVER stored in plain text. */
@Entity(tableName = "account_records", indices = [Index(value = ["email"], unique = true)])
data class AccountEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val email: String,
    val passwordHash: String,
    val salt: String,
    val iterations: Int,
    val recoveryHash: String = "",
    val recoverySalt: String = "",
    val createdAt: Long = System.currentTimeMillis(),
)

/** Persistent user profile owned by an account. */
@Entity(tableName = "user_profiles", indices = [Index(value = ["accountId"], unique = true)])
data class UserProfileEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val accountId: Long,
    val username: String,
    val email: String,
    val bio: String = "",
    val dailyGoal: Int = 2,
    val remindersEnabled: Boolean = false,
    val reminderHour: Int = 20,
    val reminderMinute: Int = 0,
    val createdAt: Long = System.currentTimeMillis(),
    val updatedAt: Long = System.currentTimeMillis(),
)

/** Seeded quiz bank (25 questions). */
@Entity(tableName = "quiz_questions")
data class QuizQuestionEntity(
    @PrimaryKey val id: Int,
    val prompt: String,
    val optionsCsv: String,
    val strengthIdsCsv: String,
    val category: String,
)

/** Individual answers for every quiz attempt, scoped by resultId. */
@Entity(tableName = "quiz_answers", indices = [Index("accountId"), Index("resultId")])
data class QuizAnswerEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val resultId: Long,
    val accountId: Long,
    val questionId: Int,
    val selectedStrengthId: String,
    val points: Int,
    val answeredAt: Long = System.currentTimeMillis(),
)

/** Saved quiz results with the automatically calculated Top 5 strengths. */
@Entity(tableName = "quiz_results", indices = [Index("accountId")])
data class QuizResultEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val accountId: Long,
    val takenAt: Long = System.currentTimeMillis(),
    val topStrengthIdsCsv: String,
    val scoresCsv: String,
    val topScore: Int,
    val totalQuestions: Int,
)

/** The 24 character strengths catalogue with definitions and examples. */
@Entity(tableName = "character_strengths")
data class CharacterStrengthEntity(
    @PrimaryKey val id: String,
    val name: String,
    val category: String,
    val meaning: String,
    val benefits: String,
    val example: String,
    val studyApplication: String,
    val workApplication: String,
    val improvementSuggestion: String = "",
    val accentIndex: Int = 0,
)

/** Rotating motivational prompts tied to character strengths. */
@Entity(tableName = "daily_prompts")
data class DailyPromptEntity(
    @PrimaryKey val id: Int,
    val strengthId: String,
    val title: String,
    val message: String,
    val context: String,
)

/** Practical study and work activities. */
@Entity(tableName = "activities")
data class ActivityEntity(
    @PrimaryKey val id: String,
    val kind: String,
    val focusArea: String,
    val strengthId: String,
    val title: String,
    val description: String,
    val stepsCsv: String,
    val durationMinutes: Int,
)

/** User-owned saved/completed activities and daily goals. */
@Entity(tableName = "saved_activities", indices = [Index("accountId"), Index("completedOn")])
data class SavedActivityEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val accountId: Long,
    val activityId: String,
    val kind: String,
    val strengthId: String,
    val title: String,
    val savedOn: String,
    val completedOn: String? = null,
    val createdAt: Long = System.currentTimeMillis(),
)

/** Weekly reflection entries recording which strengths were used. */
@Entity(tableName = "weekly_reflections", indices = [Index("accountId"), Index("weekStart")])
data class WeeklyReflectionEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val accountId: Long,
    val weekStart: String,
    val strengthIdsCsv: String,
    val mood: Int,
    val highlight: String,
    val lesson: String,
    val createdAt: Long = System.currentTimeMillis(),
    val updatedAt: Long = System.currentTimeMillis(),
)

/** Timeline of events used for progress charts, streaks and badges. */
@Entity(tableName = "progress_history", indices = [Index("accountId"), Index("date")])
data class ProgressHistoryEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val accountId: Long,
    val date: String,
    val eventType: String,
    val strengthId: String? = null,
    val note: String = "",
    val points: Int = 0,
    val createdAt: Long = System.currentTimeMillis(),
)

/** User's favourite strengths. */
@Entity(tableName = "favorite_strengths", primaryKeys = ["accountId", "strengthId"])
data class FavoriteStrengthEntity(
    val accountId: Long,
    val strengthId: String,
    val createdAt: Long = System.currentTimeMillis(),
)

/** Local feedback entries owned by the user. */
@Entity(tableName = "feedback_entries", indices = [Index("accountId")])
data class FeedbackEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val accountId: Long,
    val rating: Int,
    val message: String,
    val createdAt: Long = System.currentTimeMillis(),
)

/** Daily challenge generated/selected for a specific day. */
@Entity(tableName = "daily_challenges", indices = [Index(value = ["accountId", "date"], unique = true)])
data class DailyChallengeEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val accountId: Long,
    val date: String,
    val strengthId: String,
    val title: String,
    val description: String,
    val completed: Boolean = false,
    val createdAt: Long = System.currentTimeMillis(),
)
