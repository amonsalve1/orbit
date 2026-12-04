//
//  AddShelfSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation
import Observation

extension AddShelfSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var selectedItem: CatalogItem?
        var errorMessage: String?
        var isSubmitting = false

        let search = CatalogSearchList.ViewModel()
        let kinds: [CatalogKind] = [.music, .game, .show, .book]

        private let shelf = "lately"

        private let api: APIService

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            selectedItem != nil && !isSubmitting
        }

        var resultsToShow: [CatalogItem] {
            Array((search.results ?? []).prefix(maxResults))
        }

        private let maxResults = 4

        // MARK: - Helpers

        func selectKind(_ kind: CatalogKind) {
            search.kind = kind
            selectedItem = nil
        }

        func detailText(for item: CatalogItem) -> String {
            [item.title, item.subtitle].compactMap { $0 }.joined(separator: " by ")
        }

        // MARK: - Requests

        func submit() async -> Bool {
            guard let selectedItem else { return false }

            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                _ = try await api.addShelfItem(shelf: shelf, catalogId: selectedItem.id)
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

    }

}
