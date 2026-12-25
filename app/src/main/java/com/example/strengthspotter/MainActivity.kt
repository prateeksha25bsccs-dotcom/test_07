package com.example.strengthspotter

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Assessment
import androidx.compose.material.icons.filled.EmojiEvents
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Psychology
import androidx.compose.material.icons.filled.School
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.strengthspotter.ui.MainViewModel
import com.example.strengthspotter.ui.Route
import com.example.strengthspotter.ui.screens.ActivitiesScreen
import com.example.strengthspotter.ui.screens.BadgesScreen
import com.example.strengthspotter.ui.screens.ChallengesScreen
import com.example.strengthspotter.ui.screens.FavoritesScreen
import com.example.strengthspotter.ui.screens.FeedbackScreen
import com.example.strengthspotter.ui.screens.HelpScreen
import com.example.strengthspotter.ui.screens.HomeScreen
import com.example.strengthspotter.ui.screens.LibraryScreen
import com.example.strengthspotter.ui.screens.LoginScreen
import com.example.strengthspotter.ui.screens.PrivacyScreen
import com.example.strengthspotter.ui.screens.ProfileScreen
import com.example.strengthspotter.ui.screens.ProgressScreen
import com.example.strengthspotter.ui.screens.QuizScreen
import com.example.strengthspotter.ui.screens.ReflectScreen
import com.example.strengthspotter.ui.screens.RegisterScreen
import com.example.strengthspotter.ui.screens.ResultsScreen
import com.example.strengthspotter.ui.screens.SettingsScreen
import com.example.strengthspotter.ui.screens.SplashScreen
import com.example.strengthspotter.ui.screens.StrengthDetailScreen
import com.example.strengthspotter.ui.screens.WelcomeScreen
import com.example.strengthspotter.ui.theme.AppColors
import com.example.strengthspotter.ui.theme.StrengthSpotterTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            StrengthSpotterTheme {
                StrengthSpotterApp()
            }
        }
    }
}

private data class NavTab(val label: String, val icon: ImageVector, val route: Route)

@Composable
fun StrengthSpotterApp(vm: MainViewModel = viewModel()) {
    val state by vm.uiState.collectAsStateWithLifecycle()
    val snackbar = remember { SnackbarHostState() }

    LaunchedEffect(state.toast) {
        state.toast?.let {
            snackbar.showSnackbar(it)
            vm.clearToast()
        }
    }

    val tabs = listOf(
        NavTab("Home", Icons.Default.Home, Route.Home),
        NavTab("Quiz", Icons.Default.Psychology, Route.Quiz),
        NavTab("Activities", Icons.Default.School, Route.Activities(0)),
        NavTab("Reflect", Icons.Default.EmojiEvents, Route.Reflect),
        NavTab("Progress", Icons.Default.Assessment, Route.Progress),
    )
    val showTabs = state.route in setOf(
        Route.Home, Route.Quiz, Route.Results, Route.Library, Route.Activities(0),
        Route.Activities(1), Route.Reflect, Route.Progress, Route.Badges,
        Route.Challenges, Route.Favorites, Route.Feedback, Route.Settings,
    )

    BackHandler(enabled = showTabs && state.route != Route.Home && state.route !is Route.Activities) {
        vm.navigate(Route.Home)
    }

    Scaffold(
        snackbarHost = { SnackbarHost(snackbar) },
        bottomBar = {
            if (showTabs) {
                NavigationBar(containerColor = AppColors.Surface, tonalElevation = 4.dp) {
                    tabs.forEach { tab ->
                        val selected = when (state.route) {
                            Route.Home -> tab.route is Route.Home
                            Route.Quiz, Route.Results, Route.Library, is Route.StrengthDetail -> tab.route is Route.Quiz
                            is Route.Activities -> tab.route is Route.Activities
                            Route.Reflect -> tab.route is Route.Reflect
                            Route.Progress, Route.Badges -> tab.route is Route.Progress
                            else -> false
                        }
                        NavigationBarItem(
                            selected = selected,
                            onClick = {
                                if (tab.route is Route.Quiz) {
                                    if (state.userData?.quizResults?.firstOrNull() != null) vm.navigate(Route.Results)
                                    else vm.startQuiz()
                                } else vm.navigate(tab.route)
                            },
                            icon = { Icon(tab.icon, contentDescription = tab.label) },
                            label = { Text(tab.label, maxLines = 1) },
                            colors = NavigationBarItemDefaults.colors(
                                selectedIconColor = AppColors.Purple,
                                selectedTextColor = AppColors.Purple,
                                indicatorColor = AppColors.PurpleSoft,
                                unselectedIconColor = AppColors.Muted,
                                unselectedTextColor = AppColors.Muted,
                            ),
                        )
                    }
                }
            }
        },
    ) { padding ->
        Box(Modifier.fillMaxSize().padding(padding)) {
            when (val route = state.route) {
                Route.Splash -> SplashScreen(vm)
                Route.Welcome -> WelcomeScreen(vm)
                Route.Register -> RegisterScreen(vm)
                Route.Login -> LoginScreen(vm)
                Route.Home -> HomeScreen(vm)
                Route.Quiz -> QuizScreen(vm)
                Route.Results -> ResultsScreen(vm)
                Route.Library -> LibraryScreen(vm)
                is Route.StrengthDetail -> StrengthDetailScreen(route.strengthId, vm)
                is Route.Activities -> ActivitiesScreen(vm)
                Route.Reflect -> ReflectScreen(vm)
                Route.Progress -> ProgressScreen(vm)
                Route.Badges -> BadgesScreen(vm)
                Route.Profile -> ProfileScreen(vm)
                Route.Privacy -> PrivacyScreen(vm)
                Route.Help -> HelpScreen(vm)
                Route.Challenges -> ChallengesScreen(vm)
                Route.Favorites -> FavoritesScreen(vm)
                Route.Feedback -> FeedbackScreen(vm)
                Route.Settings -> SettingsScreen(vm)
            }
        }
    }
}
