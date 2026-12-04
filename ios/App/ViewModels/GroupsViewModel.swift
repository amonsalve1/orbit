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

        private let api: APIService
        private let sessionStore: SessionStore

        // MARK: - Init

        init(api: APIService = API.service, sessionStore: SessionStore = .shared) {
            self.api = api
            self.sessionStore = sessionStore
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

        func countText(for group: FriendGroup) -> String {
            "\(prompts[group.id]?.answers.count ?? 0) of \(group.members.count) in"
        }

        func answeredText(for prompt: Prompt) -> String {
            "in: " + prompt.answers.map(\.user.username).joined(separator: ", ")
        }

        func hasAnswered(_ prompt: Prompt) -> Bool {
            prompt.answers.contains { $0.user.id == sessionStore.session?.user.id }
        }

    }

    enum Sheet: Identifiable {

        case answer(Prompt)
        case createGroup

        var id: String {
            switch self {
            case .answer(let prompt):
                "answer-\(prompt.id)"
            case .createGroup:
                "createGroup"
            }
        }

    }

}
