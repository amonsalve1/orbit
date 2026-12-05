//
//  ReplySheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation
import Observation

extension ReplySheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var text = ""
        var errorMessage: String?
        var isSubmitting = false

        let shelfItem: ShelfItem

        private let api: APIService

        // MARK: - Init

        init(shelfItem: ShelfItem, api: APIService = API.service) {
            self.shelfItem = shelfItem
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            !trimmedText.isEmpty && !isSubmitting
        }

        private var trimmedText: String {
            text.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // MARK: - Requests

        func submit() async -> Bool {
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                _ = try await api.sendReply(itemId: shelfItem.id, text: trimmedText)
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

        // MARK: - Helpers

        func prompt(name: String) -> String {
            "tell \(name) what you think of it"
        }

    }

}
