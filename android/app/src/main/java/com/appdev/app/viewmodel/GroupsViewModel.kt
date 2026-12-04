package com.appdev.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.appdev.app.data.model.Episode
import com.appdev.app.data.model.Group
import com.appdev.app.data.model.Prompt
import com.appdev.app.data.repository.AuthRepository
import com.appdev.app.data.repository.GroupRepository
import com.appdev.app.util.userMessage
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.time.DayOfWeek
import java.time.LocalDate
import java.time.temporal.TemporalAdjusters
import javax.inject.Inject

sealed class GroupsSheet {
    data object Answer : GroupsSheet()
    data object New : GroupsSheet()
    data class Viewer(val index: Int) : GroupsSheet()
}

data class GroupsUiState(
    val me: Int? = null,
    val sheet: GroupsSheet? = null,
    val groups: List<Group>? = null,
    val selectedId: Int? = null,
    val prompts: List<Prompt> = emptyList(),
    val episodes: List<Episode> = emptyList(),
    val archive: Boolean = false,
    val draft: String = "",
    val newName: String = "",
    val newMember: String = "",
    val toast: String? = null,
    val error: String? = null
) {
    val selected: Group?
        get() = groups.orEmpty().firstOrNull { it.id == selectedId }

    val current: Prompt?
        get() {
            val monday = LocalDate.now().with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY)).toString()
            return prompts.firstOrNull { it.weekStart == monday }
        }

    val answered: Boolean
        get() = current?.answers.orEmpty().any { it.user.id == me }
}

@HiltViewModel
class GroupsViewModel @Inject constructor(
    authRepository: AuthRepository,
    private val groupRepository: GroupRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(GroupsUiState(me = authRepository.session.value?.user?.id))
    val uiState = _uiState.asStateFlow()

    init {
        load()
    }

    fun load() {
        viewModelScope.launch {
            if (_uiState.value.groups == null) {
                _uiState.update { it.copy(error = null) }
            }
            groupRepository.getGroups()
                .onSuccess { groups ->
                    val selected = _uiState.value.selectedId?.takeIf { id -> groups.any { it.id == id } }
                        ?: groups.firstOrNull()?.id
                    _uiState.update { it.copy(groups = groups, selectedId = selected, error = null) }
                    selected?.let(::loadGroup)
                }
                .onFailure { e -> _uiState.update { it.copy(error = e.userMessage()) } }
        }
    }

    fun select(group: Group) {
        _uiState.update { it.copy(selectedId = group.id, prompts = emptyList(), episodes = emptyList()) }
        loadGroup(group.id)
    }

    fun showArchive(archive: Boolean) = _uiState.update { it.copy(archive = archive) }

    fun setDraft(text: String) = _uiState.update { it.copy(draft = text) }

    fun setNewName(text: String) = _uiState.update { it.copy(newName = text) }

    fun setNewMember(text: String) = _uiState.update { it.copy(newMember = text) }

    fun clearToast() = _uiState.update { it.copy(toast = null) }

    fun setPrompt() {
        val groupId = _uiState.value.selectedId ?: return
        val text = _uiState.value.draft.trim()
        if (text.isEmpty()) return

        viewModelScope.launch {
            groupRepository.createPrompt(groupId, text)
                .onSuccess {
                    _uiState.update { it.copy(draft = "") }
                    loadGroup(groupId)
                }
                .onFailure { e -> _uiState.update { it.copy(toast = e.userMessage()) } }
        }
    }

    fun createGroup() {
        val state = _uiState.value
        val name = state.newName.trim()
        if (name.isEmpty()) return

        viewModelScope.launch {
            groupRepository.createGroup(name)
                .onSuccess { group ->
                    val members = state.newMember.split(",", " ").map { it.trim().removePrefix("@") }.filter { it.isNotEmpty() }
                    members.forEach { groupRepository.addMember(group.id, it) }
                    _uiState.update { it.copy(selectedId = group.id, newName = "", newMember = "", sheet = null) }
                    load()
                }
                .onFailure { e -> _uiState.update { it.copy(toast = e.userMessage()) } }
        }
    }

    fun showSheet(sheet: GroupsSheet?) {
        _uiState.update { it.copy(sheet = sheet) }
    }

    fun onAnswered() {
        showSheet(null)
        _uiState.value.selectedId?.let(::loadGroup)
    }

    private fun loadGroup(groupId: Int) {
        viewModelScope.launch {
            groupRepository.getPrompts(groupId).onSuccess { prompts ->
                _uiState.update { if (it.selectedId == groupId) it.copy(prompts = prompts) else it }
            }
        }
        viewModelScope.launch {
            groupRepository.getEpisodes(groupId).onSuccess { episodes ->
                _uiState.update { if (it.selectedId == groupId) it.copy(episodes = episodes) else it }
            }
        }
    }
}
