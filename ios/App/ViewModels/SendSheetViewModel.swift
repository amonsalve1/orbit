//
//  SendSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import Foundation
import Observation

extension SendSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var selectedItem: CatalogItem?
        var isPicking = false
        var note = ""
        var errorMessage: String?
        var isSubmitting = false

        private let receiverId: Int
        private let api: APIService

        // MARK: - Init

        init(receiverId: Int, api: APIService = API.service) {
            self.receiverId = receiverId
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            selectedItem != nil && !trimmedNote.isEmpty && !isSubmitting
        }

        private var trimmedNote: String {
            note.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // MARK: - Requests

        func submit() async -> Bool {
            guard let selectedItem else { return false }

            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                _ = try await api.createSend(receiverId: receiverId, catalogId: selectedItem.id, note: trimmedNote)
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

    }

}
