package com.appdev.app.ui.navigation

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.navigation.NavDestination.Companion.hasRoute
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.appdev.app.ui.components.BottomNav
import com.appdev.app.ui.components.EmptyStateView
import com.appdev.app.ui.components.OrbitBackground
import com.appdev.app.ui.screens.FriendPageScreen
import com.appdev.app.ui.screens.FriendsScreen
import com.appdev.app.ui.screens.PlansScreen
import com.appdev.app.ui.screens.ProfileScreen
import com.appdev.app.ui.screens.SystemScreen

@Composable
fun AppNavigation() {
    val navController = rememberNavController()
    val backStackEntry by navController.currentBackStackEntryAsState()
    val destination = backStackEntry?.destination
    val currentTab = Tab.entries.firstOrNull { tab -> destination?.hasRoute(tab.screen::class) == true }

    fun openTab(tab: Tab) {
        navController.navigate(tab.screen) {
            popUpTo(navController.graph.findStartDestination().id) { saveState = true }
            launchSingleTop = true
            restoreState = true
        }
    }

    OrbitBackground {
        NavHost(
            navController = navController,
            startDestination = Screen.System,
            modifier = Modifier.fillMaxSize()
        ) {
            composable<Screen.System> {
                SystemScreen(
                    onFriendClick = { navController.navigate(Screen.FriendPage(it)) },
                    onYouClick = { openTab(Tab.PROFILE) },
                    onIncomingClick = {}
                )
            }
            composable<Screen.Plans> { PlansScreen() }
            composable<Screen.Friends> {
                FriendsScreen(onFriendClick = { navController.navigate(Screen.FriendPage(it)) })
            }
            composable<Screen.Groups> { EmptyStateView(message = "groups") }
            composable<Screen.Profile> { ProfileScreen() }
            composable<Screen.FriendPage> {
                FriendPageScreen(onBack = navController::popBackStack)
            }
        }

        if (currentTab != null) {
            Box(modifier = Modifier.align(Alignment.BottomCenter).navigationBarsPadding()) {
                BottomNav(selected = currentTab, onSelect = ::openTab)
            }
        }
    }
}
