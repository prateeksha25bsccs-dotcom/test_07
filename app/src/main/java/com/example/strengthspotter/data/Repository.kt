package com.example.strengthspotter.data

import com.example.strengthspotter.domain.Logic
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.flow.first
import java.time.LocalDate

/** Single entry point for all persistent user data. Every user-owned query is scoped by accountId. */
class Repository(private val db: AppDatabase) {

    private val accounts get() = db.accountDao()
    private val profiles get() = db.profileDao()
    private val catalog get() = db.catalogDao()
    private val quiz get() = db.quizDao()
    private val activities get() = db.activityDao()
    private val reflections get() = db.reflectionDao()
    private val progress get() = db.progressDao()
    private val favorites get() = db.favoriteDao()
    private val feedback get() = db.feedbackDao()
    private val challenges get() = db.challengeDao()

    suspend fun seedCatalog() {
        // Re-seed when question bank grows (25 questions) or first run.
        if (catalog.questionCount() < Catalog.questions.size) {
            catalog.insertAllStrengths(Catalog.strengthsWithSuggestions)
            catalog.insertAllQuestions(Catalog.questions)
            catalog.insertAllPrompts(Catalog.prompts)
            catalog.insertAllActivities(Catalog.activities)
        }
    }

    suspend fun register(username: String, email: String, password: String, confirm: String): AuthOutcome {
        val cleanUser = username.trim()
        val cleanEmail = email.trim().lowercase()
        Logic.validateUsername(cleanUser)?.let { return AuthOutcome.Error(it) }
        Logic.validateEmail(cleanEmail)?.let { return AuthOutcome.Error(it) }
        if (password != confirm) return AuthOutcome.Error("Passwords do not match")
        Logic.validatePassword(password)?.let { return AuthOutcome.Error(it) }
        if (accounts.findByEmail(cleanEmail) != null) return AuthOutcome.Error("An account with this email already exists")

        val salt = PasswordHasher.randomSalt()
        val hash = PasswordHasher.hash(password, salt)
        val recovery = PasswordHasher.hashRecovery(cleanEmail, cleanUser)
        val accountId = accounts.insert(
            AccountEntity(
                email = cleanEmail,
                passwordHash = hash,
                salt = PasswordHasher.encodeSalt(salt),
                iterations = PasswordHasher.ITERATIONS,
                recoveryHash = recovery.second,
                recoverySalt = recovery.first,
            )
        )
        profiles.upsert(UserProfileEntity(accountId = accountId, username = cleanUser, email = cleanEmail))
        record(accountId, "register", note = "Account created", points = 0)
        return AuthOutcome.Success(accountId)
    }

    suspend fun login(email: String, password: String): AuthOutcome {
        val cleanEmail = email.trim().lowercase()
        Logic.validateEmail(cleanEmail)?.let { return AuthOutcome.Error(it) }
        val account = accounts.findByEmail(cleanEmail)
            ?: return AuthOutcome.Error("No account found for this email")
        if (!PasswordHasher.verify(password, account)) return AuthOutcome.Error("Incorrect password")
        return AuthOutcome.Success(account.id)
    }

    fun observeProfile(accountId: Long): Flow<UserProfileEntity?> = profiles.observe(accountId)

    suspend fun updateProfile(profile: UserProfileEntity): String? {
        Logic.validateUsername(profile.username)?.let { return it }
        profiles.update(profile.copy(updatedAt = System.currentTimeMillis()))
        return null
    }

    suspend fun changePassword(accountId: Long, current: String, next: String, confirm: String): String? {
        val account = accounts.findById(accountId) ?: return "Account not found"
        if (!PasswordHasher.verify(current, account)) return "Current password is incorrect"
        if (next != confirm) return "New passwords do not match"
        Logic.validatePassword(next)?.let { return it }
        val salt = PasswordHasher.randomSalt()
        accounts.update(
            account.copy(
                passwordHash = PasswordHasher.hash(next, salt),
                salt = PasswordHasher.encodeSalt(salt),
                iterations = PasswordHasher.ITERATIONS,
            )
        )
        record(accountId, "security", note = "Password changed")
        return null
    }

    suspend fun resetPassword(email: String, username: String, next: String, confirm: String): String? {
        val cleanEmail = email.trim().lowercase()
        val cleanUser = username.trim()
        val account = accounts.findByEmail(cleanEmail) ?: return "No account found for this email"
        val profile = profiles.get(account.id) ?: return "Profile not found"
        if (!profile.username.equals(cleanUser, ignoreCase = true)) return "Username does not match this account"
        if (!PasswordHasher.verifyRecovery(cleanEmail, cleanUser, account)) return "Recovery details could not be verified"
        if (next != confirm) return "New passwords do not match"
        Logic.validatePassword(next)?.let { return it }
        val salt = PasswordHasher.randomSalt()
        accounts.update(account.copy(passwordHash = PasswordHasher.hash(next, salt), salt = PasswordHasher.encodeSalt(salt), iterations = PasswordHasher.ITERATIONS))
        return null
    }

    suspend fun deleteAccount(accountId: Long) {
        quiz.deleteAll(accountId)
        activities.deleteAll(accountId)
        reflections.deleteAll(accountId)
        progress.deleteAll(accountId)
        favorites.deleteAll(accountId)
        feedback.deleteAll(accountId)
        challenges.deleteAll(accountId)
        val profile = profiles.get(accountId)
        val account = accounts.findById(accountId)
        if (profile != null) profiles.delete(profile)
        if (account != null) accounts.delete(account)
    }

    suspend fun catalogSnapshot(): CatalogSnapshot = CatalogSnapshot(
        questions = catalog.questions(),
        strengths = catalog.strengths(),
        prompts = catalog.prompts(),
        activities = catalog.activities(),
    )

    suspend fun accountById(id: Long): AccountEntity? = accounts.findById(id)

    fun observeFavorites(accountId: Long): Flow<List<FavoriteStrengthEntity>> = favorites.observeAll(accountId)
    fun observeFeedback(accountId: Long): Flow<List<FeedbackEntity>> = feedback.observeAll(accountId)
    fun observeChallenges(accountId: Long): Flow<List<DailyChallengeEntity>> = challenges.observeRecent(accountId)

    suspend fun toggleFavorite(accountId: Long, strengthId: String) {
        val existing = favorites.observeAll(accountId).first().any { it.strengthId == strengthId }
        if (existing) favorites.delete(accountId, strengthId) else favorites.insert(FavoriteStrengthEntity(accountId, strengthId))
    }

    suspend fun submitFeedback(accountId: Long, rating: Int, message: String): String? {
        val clean = message.trim()
        if (rating !in 1..5) return "Please choose a rating from 1 to 5"
        if (clean.length < 5) return "Please enter a little more feedback (at least 5 characters)"
        feedback.insert(FeedbackEntity(accountId = accountId, rating = rating, message = clean.take(500)))
        record(accountId, "feedback", note = "Feedback submitted", points = 2)
        return null
    }

    suspend fun ensureTodayChallenge(accountId: Long): DailyChallengeEntity {
        val today = Logic.dateKey()
        val existing = challenges.findForDate(accountId, today)
        if (existing != null) return existing
        val top = quiz.observeResults(accountId).first().firstOrNull()?.topStrengthIdsCsv?.let { Logic.split(it) } ?: emptyList()
        val strengths = catalog.strengths()
        val promptPool = catalog.prompts()
        val chosenStrength = when {
            top.isNotEmpty() -> top[today.hashCode().let { kotlin.math.abs(it) } % top.size]
            strengths.isNotEmpty() -> strengths[kotlin.math.abs(today.hashCode()) % strengths.size].id
            else -> "gratitude"
        }
        val prompt = promptPool.firstOrNull { it.strengthId == chosenStrength } ?: promptPool.firstOrNull()
        val item = DailyChallengeEntity(
            accountId = accountId,
            date = today,
            strengthId = chosenStrength,
            title = prompt?.title ?: "Use your strength today",
            description = prompt?.message ?: "Do one small action today using your strength.",
        )
        challenges.upsert(item)
        return challenges.findForDate(accountId, today) ?: item
    }

    suspend fun setChallengeCompleted(accountId: Long, challengeId: Long, completed: Boolean) {
        val today = Logic.dateKey()
        val current = challenges.findForDate(accountId, today) ?: return
        if (current.id != challengeId) return
        if (current.completed == completed) return
        challenges.update(current.copy(completed = completed))
        if (completed) {
            record(accountId, "challenge", strengthId = current.strengthId, note = "Challenge: ", points = 6)
            unlockBadges(accountId)
        }
    }

    suspend fun submitQuiz(accountId: Long, selectedStrengthIds: List<String>): Long {
        val ordered = catalog.strengths().map { it.id }
        val score = Logic.scoreQuiz(selectedStrengthIds, ordered)
        val resultId = quiz.insertResult(
            QuizResultEntity(
                accountId = accountId,
                topStrengthIdsCsv = Logic.join(score.topStrengthIds),
                scoresCsv = score.scores.entries.joinToString("|") { "${it.key}:${it.value}" },
                topScore = score.scores[score.topStrengthIds.firstOrNull()] ?: 0,
                totalQuestions = selectedStrengthIds.size,
            )
        )
        val questions = catalog.questions()
        val answers = selectedStrengthIds.mapIndexed { index, strengthId ->
            QuizAnswerEntity(
                resultId = resultId,
                accountId = accountId,
                questionId = questions.getOrNull(index)?.id ?: index + 1,
                selectedStrengthId = strengthId,
                points = 3,
            )
        }
        quiz.insertAnswers(answers)
        record(accountId, "quiz", strengthId = score.topStrengthIds.firstOrNull(),
            note = "Quiz #${quiz.observeResults(accountId).first().size}: Top 5 discovered", points = 10)
        unlockBadges(accountId)
        return resultId
    }

    suspend fun saveActivity(accountId: Long, activity: ActivityEntity): Long {
        val existing = activities.findSaved(accountId, activity.id)
        if (existing != null) return existing.id
        return activities.insertSaved(
            SavedActivityEntity(
                accountId = accountId,
                activityId = activity.id,
                kind = activity.kind,
                strengthId = activity.strengthId,
                title = activity.title,
                savedOn = Logic.dateKey(),
            )
        )
    }

    suspend fun removeSavedActivity(accountId: Long, savedId: Long) {
        val item = savedSnapshot(accountId).firstOrNull { it.id == savedId } ?: return
        activities.deleteSaved(item)
    }

    suspend fun completeActivity(accountId: Long, savedId: Long) {
        val item = savedSnapshot(accountId).firstOrNull { it.id == savedId } ?: return
        val today = Logic.dateKey()
        val isNewCompletion = item.completedOn != today
        activities.updateSaved(item.copy(completedOn = today))
        if (isNewCompletion) {
            record(accountId, "activity", strengthId = item.strengthId,
                note = item.title, points = 5)
            unlockBadges(accountId)
        }
    }

    suspend fun saveReflection(
        accountId: Long, weekKey: String, strengthIds: List<String>,
        mood: Int, highlight: String, lesson: String,
    ) {
        val existing = reflections.findForWeek(accountId, weekKey)
        val now = System.currentTimeMillis()
        if (existing != null) {
            reflections.update(existing.copy(
                strengthIdsCsv = Logic.join(strengthIds),
                mood = mood,
                highlight = highlight.trim(),
                lesson = lesson.trim(),
                updatedAt = now,
            ))
        } else {
            reflections.insert(
                WeeklyReflectionEntity(
                    accountId = accountId,
                    weekStart = weekKey,
                    strengthIdsCsv = Logic.join(strengthIds),
                    mood = mood,
                    highlight = highlight.trim(),
                    lesson = lesson.trim(),
                    createdAt = now,
                    updatedAt = now,
                )
            )
        }
        record(accountId, "reflection", note = "Weekly reflection for ${weekKey}", points = 8)
        unlockBadges(accountId)
    }

    suspend fun deleteReflection(item: WeeklyReflectionEntity) = reflections.delete(item)

    private suspend fun record(
        accountId: Long, eventType: String, strengthId: String? = null,
        note: String = "", points: Int = 0,
    ) {
        progress.insert(
            ProgressHistoryEntity(
                accountId = accountId,
                date = Logic.dateKey(),
                eventType = eventType,
                strengthId = strengthId,
                note = note,
                points = points,
            )
        )
    }

    private suspend fun unlockBadges(accountId: Long) {
        val earned = computeBadges(accountId)
        for (badge in Catalog.badges) {
            if (badge.id !in earned) continue
            val note = "Badge: ${badge.title}"
            if (progress.findByNote(accountId, note) == null) {
                record(accountId, "badge", note = note, points = 15)
            }
        }
    }

    suspend fun computeBadges(accountId: Long): Set<String> {
        val quizResults = quiz.observeResults(accountId).first()
        val saved = savedSnapshot(accountId)
        val completed = saved.filter { it.completedOn != null }
        val allHistory = progressHistory(accountId)
        val reflections = reflections.observeAll(accountId).first()
        val activeDates = allHistory.filter { it.eventType != "badge" }
            .map { it.date }.toSet() + completed.mapNotNull { it.completedOn }
        val top = (quizResults.firstOrNull()?.topStrengthIdsCsv ?: "").let { Logic.split(it) }.toSet()
        val usedTop = completed.count { it.strengthId in top }
        val goal = profiles.get(accountId)?.dailyGoal ?: 2
        val completionsByDay = completed.groupBy { it.completedOn }.mapValues { it.value.size }
        val goalHitDays = completionsByDay.count { (_, n) -> n >= goal }
        return Logic.evaluateBadges(
            quizCount = quizResults.size,
            completedActivities = completed.size,
            reflectionCount = reflections.size,
            activeDates = activeDates,
            topStrengthIds = top,
            usedTopStrengthActivities = usedTop,
            goalHitDays = goalHitDays,
            distinctActivityKinds = completed.map { it.kind }.distinct().size,
        )
    }

    private suspend fun savedSnapshot(accountId: Long) = activities.observeSaved(accountId).first()
    private suspend fun progressHistory(accountId: Long) = progress.observeAll(accountId).first()

    fun observeUserData(accountId: Long): Flow<UserDataBundle> {
        val core = combine(
            profiles.observe(accountId),
            quiz.observeResults(accountId),
            activities.observeSaved(accountId),
            reflections.observeAll(accountId),
            progress.observeAll(accountId),
        ) { profile, quizResults, saved, weekly, history ->
            CoreBundle(profile, quizResults, saved, weekly, history)
        }
        val extra = combine(
            favorites.observeAll(accountId),
            feedback.observeAll(accountId),
            challenges.observeRecent(accountId),
        ) { favs, fb, ch -> ExtraBundle(favs, fb, ch) }
        return combine(core, extra) { c, e ->
            UserDataBundle(c.profile, c.quizResults, c.saved, c.reflections, c.history, e.favorites, e.feedback, e.challenges)
        }
    }

    private data class CoreBundle(
        val profile: UserProfileEntity?,
        val quizResults: List<QuizResultEntity>,
        val saved: List<SavedActivityEntity>,
        val reflections: List<WeeklyReflectionEntity>,
        val history: List<ProgressHistoryEntity>,
    )
    private data class ExtraBundle(
        val favorites: List<FavoriteStrengthEntity>,
        val feedback: List<FeedbackEntity>,
        val challenges: List<DailyChallengeEntity>,
    )

    suspend fun exportBackup(accountId: Long): String {
        val profile = profiles.get(accountId)
        val quizResults = quiz.observeResults(accountId).first()
        val saved = activities.observeSaved(accountId).first()
        val refs = reflections.observeAll(accountId).first()
        val hist = progress.observeAll(accountId).first()
        val favs = favorites.observeAll(accountId).first()
        val fb = feedback.observeAll(accountId).first()
        val ch = challenges.observeRecent(accountId).first()
        val root = org.json.JSONObject()
        root.put("version", 1)
        root.put("exportedAt", System.currentTimeMillis())
        root.put("profile", org.json.JSONObject().apply {
            put("username", profile?.username ?: "")
            put("email", profile?.email ?: "")
            put("bio", profile?.bio ?: "")
            put("dailyGoal", profile?.dailyGoal ?: 2)
            put("remindersEnabled", profile?.remindersEnabled ?: false)
            put("reminderHour", profile?.reminderHour ?: 20)
            put("reminderMinute", profile?.reminderMinute ?: 0)
        })
        root.put("quizResults", org.json.JSONArray().apply {
            quizResults.forEach { r -> put(org.json.JSONObject().apply {
                put("takenAt", r.takenAt); put("topStrengthIdsCsv", r.topStrengthIdsCsv)
                put("scoresCsv", r.scoresCsv); put("topScore", r.topScore); put("totalQuestions", r.totalQuestions)
            }) }
        })
        root.put("savedActivities", org.json.JSONArray().apply {
            saved.forEach { a -> put(org.json.JSONObject().apply {
                put("activityId", a.activityId); put("kind", a.kind); put("strengthId", a.strengthId)
                put("title", a.title); put("savedOn", a.savedOn); put("completedOn", a.completedOn ?: "")
            }) }
        })
        root.put("reflections", org.json.JSONArray().apply {
            refs.forEach { r -> put(org.json.JSONObject().apply {
                put("weekStart", r.weekStart); put("strengthIdsCsv", r.strengthIdsCsv); put("mood", r.mood)
                put("highlight", r.highlight); put("lesson", r.lesson); put("createdAt", r.createdAt); put("updatedAt", r.updatedAt)
            }) }
        })
        root.put("history", org.json.JSONArray().apply {
            hist.take(500).forEach { h -> put(org.json.JSONObject().apply {
                put("date", h.date); put("eventType", h.eventType); put("strengthId", h.strengthId ?: "")
                put("note", h.note); put("points", h.points); put("createdAt", h.createdAt)
            }) }
        })
        root.put("favorites", org.json.JSONArray().apply { favs.forEach { put(it.strengthId) } })
        root.put("feedback", org.json.JSONArray().apply {
            fb.forEach { f -> put(org.json.JSONObject().apply { put("rating", f.rating); put("message", f.message); put("createdAt", f.createdAt) }) }
        })
        root.put("challenges", org.json.JSONArray().apply {
            ch.forEach { c -> put(org.json.JSONObject().apply {
                put("date", c.date); put("strengthId", c.strengthId); put("title", c.title)
                put("description", c.description); put("completed", c.completed)
            }) }
        })
        return root.toString(2)
    }

    suspend fun importBackup(accountId: Long, json: String): String? {
        return try {
            val root = org.json.JSONObject(json)
            val p = root.optJSONObject("profile")
            if (p != null) {
                val current = profiles.get(accountId) ?: return "Profile not found"
                profiles.update(current.copy(
                    username = p.optString("username", current.username).ifBlank { current.username },
                    bio = p.optString("bio", current.bio),
                    dailyGoal = p.optInt("dailyGoal", current.dailyGoal).coerceIn(1, 10),
                    remindersEnabled = p.optBoolean("remindersEnabled", current.remindersEnabled),
                    reminderHour = p.optInt("reminderHour", current.reminderHour),
                    reminderMinute = p.optInt("reminderMinute", current.reminderMinute),
                    updatedAt = System.currentTimeMillis(),
                ))
            }
            val favArr = root.optJSONArray("favorites") ?: org.json.JSONArray()
            for (i in 0 until favArr.length()) {
                val id = favArr.optString(i)
                if (id.isNotBlank()) favorites.insert(FavoriteStrengthEntity(accountId, id))
            }
            val refArr = root.optJSONArray("reflections") ?: org.json.JSONArray()
            for (i in 0 until refArr.length()) {
                val o = refArr.getJSONObject(i)
                val week = o.optString("weekStart")
                if (week.isBlank()) continue
                if (reflections.findForWeek(accountId, week) == null) {
                    reflections.insert(WeeklyReflectionEntity(accountId = accountId, weekStart = week,
                        strengthIdsCsv = o.optString("strengthIdsCsv"), mood = o.optInt("mood", 3),
                        highlight = o.optString("highlight"), lesson = o.optString("lesson"),
                        createdAt = o.optLong("createdAt", System.currentTimeMillis()),
                        updatedAt = o.optLong("updatedAt", System.currentTimeMillis())))
                }
            }
            val fbArr = root.optJSONArray("feedback") ?: org.json.JSONArray()
            for (i in 0 until fbArr.length()) {
                val o = fbArr.getJSONObject(i)
                val msg = o.optString("message")
                if (msg.isNotBlank()) feedback.insert(FeedbackEntity(accountId = accountId, rating = o.optInt("rating", 5), message = msg, createdAt = o.optLong("createdAt", System.currentTimeMillis())))
            }
            val chArr = root.optJSONArray("challenges") ?: org.json.JSONArray()
            for (i in 0 until chArr.length()) {
                val o = chArr.getJSONObject(i)
                val date = o.optString("date")
                if (date.isBlank()) continue
                if (challenges.findForDate(accountId, date) == null) {
                    challenges.upsert(DailyChallengeEntity(accountId = accountId, date = date, strengthId = o.optString("strengthId", "gratitude"),
                        title = o.optString("title"), description = o.optString("description"), completed = o.optBoolean("completed", false)))
                }
            }
            record(accountId, "backup", note = "Backup imported")
            null
        } catch (e: Exception) {
            "Could not import backup: ${e.message ?: "invalid file"}"
        }
    }
}

sealed interface AuthOutcome {
    data class Success(val accountId: Long) : AuthOutcome
    data class Error(val message: String) : AuthOutcome
}

data class CatalogSnapshot(
    val questions: List<QuizQuestionEntity>,
    val strengths: List<CharacterStrengthEntity>,
    val prompts: List<DailyPromptEntity>,
    val activities: List<ActivityEntity>,
)

data class UserDataBundle(
    val profile: UserProfileEntity?,
    val quizResults: List<QuizResultEntity>,
    val savedActivities: List<SavedActivityEntity>,
    val reflections: List<WeeklyReflectionEntity>,
    val history: List<ProgressHistoryEntity>,
    val favorites: List<FavoriteStrengthEntity> = emptyList(),
    val feedback: List<FeedbackEntity> = emptyList(),
    val challenges: List<DailyChallengeEntity> = emptyList(),
)
