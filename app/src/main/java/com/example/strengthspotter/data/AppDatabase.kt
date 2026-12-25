package com.example.strengthspotter.data

import android.content.Context
import androidx.room.Database
import androidx.room.Room
import androidx.room.RoomDatabase

@Database(
    entities = [
        AccountEntity::class,
        UserProfileEntity::class,
        QuizQuestionEntity::class,
        QuizAnswerEntity::class,
        QuizResultEntity::class,
        CharacterStrengthEntity::class,
        DailyPromptEntity::class,
        ActivityEntity::class,
        SavedActivityEntity::class,
        WeeklyReflectionEntity::class,
        ProgressHistoryEntity::class,
        FavoriteStrengthEntity::class,
        FeedbackEntity::class,
        DailyChallengeEntity::class,
    ],
    version = 2,
    exportSchema = false,
)
abstract class AppDatabase : RoomDatabase() {
    abstract fun accountDao(): AccountDao
    abstract fun profileDao(): ProfileDao
    abstract fun catalogDao(): CatalogDao
    abstract fun quizDao(): QuizDao
    abstract fun activityDao(): ActivityDao
    abstract fun reflectionDao(): ReflectionDao
    abstract fun progressDao(): ProgressDao
    abstract fun favoriteDao(): FavoriteDao
    abstract fun feedbackDao(): FeedbackDao
    abstract fun challengeDao(): ChallengeDao

    companion object {
        @Volatile
        private var INSTANCE: AppDatabase? = null

        fun getInstance(context: Context): AppDatabase =
            INSTANCE ?: synchronized(this) {
                INSTANCE ?: Room.databaseBuilder(
                    context.applicationContext,
                    AppDatabase::class.java,
                    "strengthspotter.db",
                ).fallbackToDestructiveMigration(dropAllTables = true).build().also { INSTANCE = it }
            }
    }
}
