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

        var submittingMethod: CheckInMethod?
        var errorMessage: String?

        private let friendId: Int
        private let api: APIService

        // MARK: - Init

        init(friendId: Int, api: APIService = API.service) {
            self.friendId = friendId
            self.api = api
        }

        // MARK: - Requests

        func checkIn(_ how: CheckInMethod) async -> Bool {
            submittingMethod = how
            errorMessage = nil
            defer { submittingMethod = nil }

            do {
                _ = try await api.checkIn(friendId: friendId, how: how)
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

    }

}
