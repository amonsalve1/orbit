package com.appdev.app.data.model

import androidx.compose.ui.graphics.Color
import com.appdev.app.util.Outlines

enum class MoodFamily(val color: Color, val outline: FloatArray) {
    BRIGHT(Color(0xFF6E7DFF), Outlines.BRIGHT),
    BUZZING(Color(0xFF5FB8F0), Outlines.BUZZING),
    STEADY(Color(0xFFA3A9F2), Outlines.STEADY),
    STRETCHED(Color(0xFF7A55C8), Outlines.STRETCHED),
    HEAVY(Color(0xFFB5689E), Outlines.HEAVY)
}

enum class Mood(val label: String, val family: MoodFamily, val color: Color) {
    HAPPY("happy", MoodFamily.BRIGHT, Color(0xFF8F9BFF)),
    PROUD("proud", MoodFamily.BRIGHT, Color(0xFF7C86F0)),
    GRATEFUL("grateful", MoodFamily.BRIGHT, Color(0xFFA9B2FF)),
    LOVED("loved", MoodFamily.BRIGHT, Color(0xFF8E86F2)),
    EXCITED("excited", MoodFamily.BUZZING, Color(0xFF4FA9F2)),
    HYPED("hyped", MoodFamily.BUZZING, Color(0xFF3E9BE8)),
    INSPIRED("inspired", MoodFamily.BUZZING, Color(0xFF82CBF3)),
    LOCKED_IN("locked in", MoodFamily.BUZZING, Color(0xFF5A9FD6)),
    OKAY("okay", MoodFamily.STEADY, Color(0xFFA3A9F2)),
    CALM("calm", MoodFamily.STEADY, Color(0xFFBCC2F6)),
    COZY("cozy", MoodFamily.STEADY, Color(0xFFC4BBEE)),
    NOSTALGIC("nostalgic", MoodFamily.STEADY, Color(0xFFB2ADD9)),
    TIRED("tired", MoodFamily.STRETCHED, Color(0xFF8670B8)),
    SWAMPED("swamped", MoodFamily.STRETCHED, Color(0xFF7A55C8)),
    STRESSED("stressed", MoodFamily.STRETCHED, Color(0xFF8B5FD8)),
    BURNT_OUT("burnt out", MoodFamily.STRETCHED, Color(0xFF64479E)),
    SAD("sad", MoodFamily.HEAVY, Color(0xFF9A5E93)),
    LONELY("lonely", MoodFamily.HEAVY, Color(0xFFB5689E)),
    HOMESICK("homesick", MoodFamily.HEAVY, Color(0xFFC47CA6)),
    ANXIOUS("anxious", MoodFamily.HEAVY, Color(0xFFA86FB8));

    companion object {
        fun from(name: String?): Mood = entries.firstOrNull { it.label == name } ?: OKAY
    }
}
