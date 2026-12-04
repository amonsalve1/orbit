//
//  CreateGroupSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation
import Observation

extension CreateGroupSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var name = ""
        var friends: [Friend]?
        var selected: Set<Friend> = []
        var errorMessage: String?
        var isSubmitting = false

        private let api: APIService

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            !trimmedName.isEmpty && !selected.isEmpty && !isSubmitting
        }

        private var trimmedName: String {
            name.trimmingCharacters(in: .whitespaces)
        }

        // MARK: - Requests

        func fetchFriends() async {
            do {
                friends = try await api.fetchFriends().friends
            } catch where !error.isCancellation {
                errorMessage = error.localizedDescription
            } catch {}
        }

        func submit() async -> Bool {
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                let group = try await api.createGroup(name: trimmedName)
                for friend in selected {
                    _ = try await api.addMember(groupId: group.id, username: friend.username)
                }
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

        // MARK: - Helpers

        func toggle(_ friend: Friend) {
            if selected.contains(friend) {
                selected.remove(friend)
            } else {
                selected.insert(friend)
            }
        }

    }

}
