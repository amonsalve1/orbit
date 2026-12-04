//
//  GroupsViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation
import Observation

extension GroupsView {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var groups: [FriendGroup]?
        var prompts: [Int: Prompt] = [:]
        var errorMessage: String?
        var sheet: Sheet?
        var selectedGroupId: Int?
        var tab: Tab = .search
        var query = ""

        private let api: APIService
        private let sessionStore: SessionStore

        // MARK: - Init

        init(api: APIService = API.service, sessionStore: SessionStore = .shared) {
            self.api = api
            self.sessionStore = sessionStore
        }

        // MARK: - Computed Properties

        var selectedGroup: FriendGroup? {
            groups?.first { $0.id == selectedGroupId } ?? groups?.first
        }

        var selectedPrompt: Prompt? {
            selectedGroup.flatMap { prompts[$0.id] }
        }

        var promptText: String {
            selectedPrompt?.text ?? "no prompt this week yet"
        }

        var hasAnsweredSelected: Bool {
            selectedPrompt.map(hasAnswered) ?? false
        }

        var visibleAnswers: [Answer] {
            let search = query.trimmingCharacters(in: .whitespaces).lowercased()
            let answers = selectedPrompt?.answers ?? []
            guard !search.isEmpty else { return answers }
            return answers.filter { $0.user.username.contains(search) || $0.user.name.lowercased().contains(search) }
        }

        // MARK: - Requests

        func fetch() async {
            if groups == nil {
                errorMessage = nil
            }

            do {
                let fetched = try await api.fetchGroups().groups
                prompts = try await newestPrompts(for: fetched)
                groups = fetched
            } catch where !error.isCancellation {
                errorMessage = error.localizedDescription
            } catch {}
        }

        private func newestPrompts(for groups: [FriendGroup]) async throws -> [Int: Prompt] {
            try await withThrowingTaskGroup(of: (Int, Prompt?).self) { taskGroup in
                for group in groups {
                    taskGroup.addTask { [api] in
                        let prompts = try await api.fetchPrompts(groupId: group.id).prompts
                        return (group.id, prompts.max { $0.weekStart < $1.weekStart })
                    }
                }

                var newest: [Int: Prompt] = [:]
                for try await (groupId, prompt) in taskGroup {
                    newest[groupId] = prompt
                }
                return newest
            }
        }

        // MARK: - Helpers

        func hasAnswered(_ prompt: Prompt) -> Bool {
            prompt.answers.contains { $0.user.id == sessionStore.session?.user.id }
        }

    }

    enum Tab: CaseIterable {

        case search
        case archive

        var title: String {
            switch self {
            case .search:
                "search"
            case .archive:
                "archive"
            }
        }

    }

    enum Sheet: Identifiable {

        case answer(Prompt)
        case createGroup
        case recap(FriendGroup)

        var id: String {
            switch self {
            case .answer(let prompt):
                "answer-\(prompt.id)"
            case .createGroup:
                "createGroup"
            case .recap(let group):
                "recap-\(group.id)"
            }
        }

    }

}
