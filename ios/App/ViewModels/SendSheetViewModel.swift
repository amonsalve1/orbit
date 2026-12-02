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

        var kind: CatalogKind = .music
        var query = ""
        var results: [CatalogItem]?
        var searchMessage: String?
        var selectedItem: CatalogItem?
        var note = ""
        var errorMessage: String?
        var isSubmitting = false

        private let receiverId: Int
        private let api: APIService
        private let debounce = Duration.milliseconds(300)

        // MARK: - Init

        init(receiverId: Int, api: APIService = API.service) {
            self.receiverId = receiverId
            self.api = api
        }

        // MARK: - Computed Properties

        var searchKey: String {
            "\(kind.rawValue)-\(trimmedQuery)"
        }

        var canSubmit: Bool {
            selectedItem != nil && !trimmedNote.isEmpty && !isSubmitting
        }

        private var trimmedQuery: String {
            query.trimmingCharacters(in: .whitespaces)
        }

        private var trimmedNote: String {
            note.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // MARK: - Requests

        func search() async {
            searchMessage = nil

            guard !trimmedQuery.isEmpty else {
                results = nil
                return
            }

            do {
                try await Task.sleep(for: debounce)
                results = try await api.search(kind: kind, query: trimmedQuery).results
            } catch let error as APIError where error.statusCode == 503 {
                results = []
                searchMessage = "search isn't available for this yet"
            } catch where !error.isCancellation {
                results = []
                searchMessage = error.localizedDescription
            } catch {}
        }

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
