package com.example.strengthspotter.data

import androidx.room.Dao
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import kotlinx.coroutines.flow.Flow

@Dao
interface AccountDao {
    @Query("SELECT * FROM account_records WHERE email = :email COLLATE NOCASE LIMIT 1")
    suspend fun findByEmail(email: String): AccountEntity?

    @Query("SELECT * FROM account_records WHERE id = :id LIMIT 1")
    suspend fun findById(id: Long): AccountEntity?

    @Insert(onConflict = OnConflictStrategy.ABORT)
    suspend fun insert(account: AccountEntity): Long

    @Update
    suspend fun update(account: AccountEntity)

    @Delete
    suspend fun delete(account: AccountEntity)
}

@Dao
interface ProfileDao {
    @Query("SELECT * FROM user_profiles WHERE accountId = :accountId LIMIT 1")
    fun observe(accountId: Long): Flow<UserProfileEntity?>

    @Query("SELECT * FROM user_profiles WHERE accountId = :accountId LIMIT 1")
    suspend fun get(accountId: Long): UserProfileEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(profile: UserProfileEntity)

    @Update
    suspend fun update(profile: UserProfileEntity)

    @Delete
    suspend fun delete(profile: UserProfileEntity)
}

@Dao
interface CatalogDao {
    @Query("SELECT * FROM quiz_questions ORDER BY id")
    suspend fun questions(): List<QuizQuestionEntity>

    @Query("SELECT * FROM character_strengths ORDER BY name")
    suspend fun strengths(): List<CharacterStrengthEntity>

    @Query("SELECT * FROM daily_prompts ORDER BY id")
    suspend fun prompts(): List<DailyPromptEntity>

    @Query("SELECT * FROM activities ORDER BY kind, title")
    suspend fun activities(): List<ActivityEntity>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAllStrengths(items: List<CharacterStrengthEntity>)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAllQuestions(items: List<QuizQuestionEntity>)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAllPrompts(items: List<DailyPromptEntity>)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAllActivities(items: List<ActivityEntity>)

    @Query("SELECT COUNT(*) FROM quiz_questions")
    suspend fun questionCount(): Int
}

@Dao
interface QuizDao {
    @Insert
    suspend fun insertResult(result: QuizResultEntity): Long

    @Insert
    suspend fun insertAnswers(answers: List<QuizAnswerEntity>)

    @Query("SELECT * FROM quiz_results WHERE accountId = :accountId ORDER BY takenAt DESC")
    fun observeResults(accountId: Long): Flow<List<QuizResultEntity>>

    @Query("SELECT * FROM quiz_answers WHERE resultId = :resultId ORDER BY questionId")
    suspend fun answersFor(resultId: Long): List<QuizAnswerEntity>

    @Query("DELETE FROM quiz_results WHERE accountId = :accountId")
    suspend fun deleteAll(accountId: Long)
}

@Dao
interface ActivityDao {
    @Insert
    suspend fun insertSaved(item: SavedActivityEntity): Long

    @Update
    suspend fun updateSaved(item: SavedActivityEntity)

    @Delete
    suspend fun deleteSaved(item: SavedActivityEntity)

    @Query("SELECT * FROM saved_activities WHERE accountId = :accountId ORDER BY createdAt DESC")
    fun observeSaved(accountId: Long): Flow<List<SavedActivityEntity>>

    @Query("SELECT * FROM saved_activities WHERE accountId = :accountId AND activityId = :activityId ORDER BY createdAt DESC LIMIT 1")
    suspend fun findSaved(accountId: Long, activityId: String): SavedActivityEntity?

    @Query("DELETE FROM saved_activities WHERE accountId = :accountId")
    suspend fun deleteAll(accountId: Long)
}

@Dao
interface ReflectionDao {
    @Insert
    suspend fun insert(item: WeeklyReflectionEntity): Long

    @Update
    suspend fun update(item: WeeklyReflectionEntity)

    @Delete
    suspend fun delete(item: WeeklyReflectionEntity)

    @Query("SELECT * FROM weekly_reflections WHERE accountId = :accountId ORDER BY weekStart DESC, updatedAt DESC")
    fun observeAll(accountId: Long): Flow<List<WeeklyReflectionEntity>>

    @Query("SELECT * FROM weekly_reflections WHERE accountId = :accountId AND weekStart = :weekStart ORDER BY updatedAt DESC LIMIT 1")
    suspend fun findForWeek(accountId: Long, weekStart: String): WeeklyReflectionEntity?

    @Query("DELETE FROM weekly_reflections WHERE accountId = :accountId")
    suspend fun deleteAll(accountId: Long)
}

@Dao
interface ProgressDao {
    @Insert
    suspend fun insert(item: ProgressHistoryEntity): Long

    @Query("SELECT * FROM progress_history WHERE accountId = :accountId ORDER BY date DESC, createdAt DESC")
    fun observeAll(accountId: Long): Flow<List<ProgressHistoryEntity>>

    @Query("SELECT * FROM progress_history WHERE accountId = :accountId AND note = :note LIMIT 1")
    suspend fun findByNote(accountId: Long, note: String): ProgressHistoryEntity?

    @Delete
    suspend fun delete(item: ProgressHistoryEntity)

    @Query("DELETE FROM progress_history WHERE accountId = :accountId")
    suspend fun deleteAll(accountId: Long)
}

@Dao
interface FavoriteDao {
    @Query("SELECT * FROM favorite_strengths WHERE accountId = :accountId")
    fun observeAll(accountId: Long): Flow<List<FavoriteStrengthEntity>>

    @Insert(onConflict = OnConflictStrategy.IGNORE)
    suspend fun insert(item: FavoriteStrengthEntity)

    @Query("DELETE FROM favorite_strengths WHERE accountId = :accountId AND strengthId = :strengthId")
    suspend fun delete(accountId: Long, strengthId: String)

    @Query("DELETE FROM favorite_strengths WHERE accountId = :accountId")
    suspend fun deleteAll(accountId: Long)
}

@Dao
interface FeedbackDao {
    @Insert
    suspend fun insert(item: FeedbackEntity): Long

    @Query("SELECT * FROM feedback_entries WHERE accountId = :accountId ORDER BY createdAt DESC")
    fun observeAll(accountId: Long): Flow<List<FeedbackEntity>>

    @Query("DELETE FROM feedback_entries WHERE accountId = :accountId")
    suspend fun deleteAll(accountId: Long)
}

@Dao
interface ChallengeDao {
    @Query("SELECT * FROM daily_challenges WHERE accountId = :accountId AND date = :date LIMIT 1")
    suspend fun findForDate(accountId: Long, date: String): DailyChallengeEntity?

    @Query("SELECT * FROM daily_challenges WHERE accountId = :accountId ORDER BY date DESC LIMIT 30")
    fun observeRecent(accountId: Long): Flow<List<DailyChallengeEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(item: DailyChallengeEntity)

    @Update
    suspend fun update(item: DailyChallengeEntity)

    @Query("DELETE FROM daily_challenges WHERE accountId = :accountId")
    suspend fun deleteAll(accountId: Long)
}
