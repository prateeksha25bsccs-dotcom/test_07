package com.example.strengthspotter.ui

import android.app.Application
import android.content.Context
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey
import com.example.strengthspotter.data.AppDatabase
import com.example.strengthspotter.data.AuthOutcome
import com.example.strengthspotter.data.Catalog
import com.example.strengthspotter.data.CatalogSnapshot
import com.example.strengthspotter.data.DailyChallengeEntity
import com.example.strengthspotter.data.Repository
import com.example.strengthspotter.data.UserDataBundle
import com.example.strengthspotter.data.UserProfileEntity
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.firstOrNull
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

sealed interface Route {
    data object Splash : Route
    data object Welcome : Route
    data object Register : Route
    data object Login : Route
    data object Home : Route
    data object Quiz : Route
    data object Results : Route
    data object Library : Route
    data class StrengthDetail(val strengthId: String) : Route
    data class Activities(val tab: Int) : Route
    data object Reflect : Route
    data object Progress : Route
    data object Badges : Route
    data object Profile : Route
    data object Privacy : Route
    data object Help : Route
    data object Challenges : Route
    data object Favorites : Route
    data object Feedback : Route
    data object Settings : Route
}

data class UiState(
    val route: Route = Route.Splash,
    val accountId: Long? = null,
    val catalog: CatalogSnapshot? = null,
    val userData: UserDataBundle? = null,
    val badges: Set<String> = emptySet(),
    val quizIndex: Int = 0,
    val quizAnswers: List<String> = emptyList(),
    val detailStrengthId: String? = null,
    val activityTab: Int = 0,
    val toast: String? = null,
    val busy: Boolean = false,
)

class MainViewModel(application: Application) : AndroidViewModel(application) {
    private val prefs by lazy {
        val masterKey = MasterKey.Builder(application)
            .setKeyScheme(MasterKey.KeyScheme.AES256_GCM)
            .build()
        EncryptedSharedPreferences.create(
            application,
            "strengthspotter_secure_session",
            masterKey,
            EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
            EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM,
        )
    }
    val repository: Repository by lazy { Repository(AppDatabase.getInstance(application)) }

    private val _uiState = MutableStateFlow(UiState())
    val uiState: StateFlow<UiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            runCatching {
                repository.seedCatalog()
                _uiState.update { it.copy(catalog = repository.catalogSnapshot()) }
                val savedId = prefs.getLong("account_id", -1L)
                val account = if (savedId > 0) repository.observeProfile(savedId).firstOrNull() else null
                if (account != null) {
                    _uiState.update { it.copy(accountId = savedId) }
                    observeUserData(savedId)
                    runCatching { repository.ensureTodayChallenge(savedId) }
                }
            }.onFailure { _uiState.update { s -> s.copy(toast = "Startup issue: ") } }
        }
    }

    private fun observeUserData(accountId: Long) {
        viewModelScope.launch {
            repository.observeUserData(accountId).collect { bundle ->
                _uiState.update { it.copy(userData = bundle) }
                refreshBadges(accountId)
            }
        }
    }

    private fun refreshBadges(accountId: Long) {
        viewModelScope.launch {
            _uiState.update { it.copy(badges = repository.computeBadges(accountId)) }
        }
    }

    fun onSplashFinished() {
        val signedIn = _uiState.value.accountId != null
        navigate(if (signedIn) Route.Home else Route.Welcome)
    }

    fun navigate(route: Route) {
        _uiState.update {
            when (route) {
                is Route.Activities -> it.copy(route = route, activityTab = route.tab)
                is Route.StrengthDetail -> it.copy(route = route, detailStrengthId = route.strengthId)
                else -> it.copy(route = route)
            }
        }
        val id = _uiState.value.accountId
        if (id != null && route !is Route.Splash) refreshBadges(id)
    }

    fun toast(message: String) = _uiState.update { it.copy(toast = message) }
    fun clearToast() = _uiState.update { it.copy(toast = null) }

    fun register(username: String, email: String, password: String, confirm: String) = viewModelScope.launch {
        _uiState.update { it.copy(busy = true) }
        when (val result = repository.register(username, email, password, confirm)) {
            is AuthOutcome.Success -> signIn(result.accountId)
            is AuthOutcome.Error -> _uiState.update { it.copy(busy = false, toast = result.message) }
        }
    }

    fun login(email: String, password: String) = viewModelScope.launch {
        _uiState.update { it.copy(busy = true) }
        when (val result = repository.login(email, password)) {
            is AuthOutcome.Success -> signIn(result.accountId)
            is AuthOutcome.Error -> _uiState.update { it.copy(busy = false, toast = result.message) }
        }
    }

    private fun signIn(accountId: Long) {
        prefs.edit().putLong("account_id", accountId).apply()
        _uiState.update { it.copy(accountId = accountId, busy = false, route = Route.Home) }
        observeUserData(accountId)
    }

    fun logout() {
        prefs.edit().remove("account_id").apply()
        _uiState.update {
            it.copy(accountId = null, userData = null, badges = emptySet(), route = Route.Welcome,
                quizIndex = 0, quizAnswers = emptyList(), toast = "Signed out safely")
        }
    }

    fun updateProfile(profile: UserProfileEntity) = viewModelScope.launch {
        val error = repository.updateProfile(profile)
        if (error != null) toast(error) else toast("Profile updated")
    }

    fun changePassword(current: String, next: String, confirm: String) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        val error = repository.changePassword(accountId, current, next, confirm)
        if (error != null) toast(error) else toast("Password changed securely")
    }

    fun deleteAccount() = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        repository.deleteAccount(accountId)
        logout()
        toast("Account and all personal data deleted")
    }

    fun startQuiz() = _uiState.update { it.copy(quizIndex = 0, quizAnswers = emptyList(), route = Route.Quiz) }

    fun selectQuizOption(strengthId: String) {
        val state = _uiState.value
        val answers = state.quizAnswers.toMutableList()
        if (answers.size <= state.quizIndex) answers.add(strengthId) else answers[state.quizIndex] = strengthId
        _uiState.update { it.copy(quizAnswers = answers) }
    }

    fun nextQuizQuestion() {
        val state = _uiState.value
        val total = state.catalog?.questions?.size ?: 0
        if (state.quizIndex < total - 1) {
            _uiState.update { it.copy(quizIndex = it.quizIndex + 1) }
        } else {
            submitQuiz()
        }
    }

    fun previousQuizQuestion() = _uiState.update {
        it.copy(quizIndex = (it.quizIndex - 1).coerceAtLeast(0))
    }

    fun submitQuiz() = viewModelScope.launch {
        val state = _uiState.value
        val accountId = state.accountId ?: return@launch
        val total = state.catalog?.questions?.size ?: 0
        if (state.quizAnswers.size < total) {
            toast("Answer all ${total} questions to see your Top 5")
            return@launch
        }
        _uiState.update { it.copy(busy = true) }
        repository.submitQuiz(accountId, state.quizAnswers)
        _uiState.update { it.copy(busy = false, route = Route.Results, toast = "Your Top 5 strengths are ready!") }
    }

    fun saveActivity(activityId: String) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        val activity = _uiState.value.catalog?.activities?.firstOrNull { it.id == activityId } ?: return@launch
        repository.saveActivity(accountId, activity)
        toast("Saved to your activity plan")
    }

    fun completeActivity(savedId: Long) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        repository.completeActivity(accountId, savedId)
        toast("Activity completed +5 points")
    }

    fun removeSavedActivity(savedId: Long) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        repository.removeSavedActivity(accountId, savedId)
        toast("Removed from your plan")
    }

    fun saveReflection(weekKey: String, strengthIds: List<String>, mood: Int, highlight: String, lesson: String) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        if (strengthIds.isEmpty()) {
            toast("Choose at least one strength you used this week")
            return@launch
        }
        repository.saveReflection(accountId, weekKey, strengthIds, mood, highlight, lesson)
        toast("Weekly reflection saved")
    }

    fun deleteReflection(id: Long) = viewModelScope.launch {
        val item = _uiState.value.userData?.reflections?.firstOrNull { it.id == id } ?: return@launch
        repository.deleteReflection(item)
        toast("Reflection deleted")
    }

    fun toggleFavorite(strengthId: String) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        runCatching { repository.toggleFavorite(accountId, strengthId) }
            .onFailure { toast(it.message ?: "Could not update favourite") }
    }

    fun submitFeedback(rating: Int, message: String) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        val err = repository.submitFeedback(accountId, rating, message)
        if (err != null) toast(err) else toast("Feedback saved. Thank you!")
    }

    fun ensureTodayChallenge() = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        runCatching { repository.ensureTodayChallenge(accountId) }
            .onFailure { toast("Could not load today's challenge") }
    }

    fun setChallengeCompleted(challenge: DailyChallengeEntity, completed: Boolean) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        runCatching { repository.setChallengeCompleted(accountId, challenge.id, completed) }
            .onSuccess { if (completed) toast("Challenge completed +6 points") }
            .onFailure { toast(it.message ?: "Could not update challenge") }
    }

    fun resetPassword(email: String, username: String, next: String, confirm: String, onDone: (Boolean) -> Unit = {}) = viewModelScope.launch {
        _uiState.update { it.copy(busy = true) }
        val err = repository.resetPassword(email, username, next, confirm)
        _uiState.update { it.copy(busy = false) }
        if (err != null) { toast(err); onDone(false) } else { toast("Password reset. Please sign in."); onDone(true) }
    }

    fun exportBackup(onResult: (String?) -> Unit) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: run { toast("Sign in first"); onResult(null); return@launch }
        runCatching { repository.exportBackup(accountId) }
            .onSuccess { onResult(it) }
            .onFailure { toast("Backup failed: "); onResult(null) }
    }

    fun importBackup(json: String) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        val err = repository.importBackup(accountId, json)
        if (err != null) toast(err) else toast("Backup restored")
    }

    fun updateReminder(enabled: Boolean, hour: Int, minute: Int) = viewModelScope.launch {
        val accountId = _uiState.value.accountId ?: return@launch
        val profile = _uiState.value.userData?.profile ?: return@launch
        repository.updateProfile(profile.copy(remindersEnabled = enabled, reminderHour = hour, reminderMinute = minute))
        ReminderScheduler.schedule(getApplication(), enabled, hour, minute)
        toast(if (enabled) "Daily reminder set" else "Reminder turned off")
    }
}
