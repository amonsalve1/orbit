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
        var shelf = "lately"
        var errorMessage: String?
        var isSubmitting = false

        let shelves = ["lately", "favorites"]

        private let api: APIService

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            selectedItem != nil && !isSubmitting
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
