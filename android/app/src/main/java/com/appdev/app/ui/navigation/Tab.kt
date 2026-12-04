package com.appdev.app.ui.navigation

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.Public
import androidx.compose.material.icons.outlined.RocketLaunch
import androidx.compose.material.icons.outlined.Sensors
import androidx.compose.material.icons.outlined.Timeline
import androidx.compose.material.icons.outlined.TrackChanges
import androidx.compose.ui.graphics.vector.ImageVector

enum class Tab(
    val title: String,
    val icon: ImageVector,
    val screen: Screen
) {
    SYSTEM("system", Icons.Outlined.TrackChanges, Screen.System),
    PLANS("plans", Icons.Outlined.RocketLaunch, Screen.Plans),
    FRIENDS("friends", Icons.Outlined.Sensors, Screen.Friends),
    GROUPS("groups", Icons.Outlined.Timeline, Screen.Groups),
    PROFILE("profile", Icons.Outlined.Public, Screen.Profile)
}
