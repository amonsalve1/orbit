package com.appdev.app.ui.navigation

import kotlinx.serialization.Serializable

@Serializable
sealed class Screen {
    @Serializable
    data object System : Screen()

    @Serializable
    data object Plans : Screen()

    @Serializable
    data object Friends : Screen()

    @Serializable
    data object Groups : Screen()

    @Serializable
    data object Profile : Screen()

    @Serializable
    data class FriendPage(val friendId: Int) : Screen()

    @Serializable
    data object CatchUp : Screen()
}
