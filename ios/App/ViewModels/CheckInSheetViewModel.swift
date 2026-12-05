//
//  CheckInSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation
import Observation

extension CheckInSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var method: CheckInMethod?
        var errorMessage: String?
        var isSubmitting = false

        let methods: [CheckInMethod] = [.call, .text, .facetime, .inPerson, .other]

        private let friendId: Int
        private let api: APIService

        // MARK: - Init

        init(friendId: Int, api: APIService = API.service) {
            self.friendId = friendId
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            method != nil && !isSubmitting
        }

        // MARK: - Requests

        func submit() async -> Bool {
            guard let method else { return false }

            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                _ = try await api.checkIn(friendId: friendId, how: method)
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

    }

}
