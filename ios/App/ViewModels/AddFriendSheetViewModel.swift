//
//  AddFriendSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import Foundation
import Observation

extension AddFriendSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var username = ""
        var errorMessage: String?
        var isSubmitting = false

        private let api: APIService

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            !trimmedUsername.isEmpty && !isSubmitting
        }

        private var trimmedUsername: String {
            username.trimmingCharacters(in: .whitespaces)
        }

        // MARK: - Requests

        func submit() async -> Bool {
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                _ = try await api.sendFriendRequest(username: trimmedUsername)
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

    }

}
