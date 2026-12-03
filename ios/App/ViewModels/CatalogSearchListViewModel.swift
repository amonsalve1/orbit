//
//  CatalogSearchListViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation
import Observation

extension CatalogSearchList {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var kind: CatalogKind = .music
        var query = ""
        var results: [CatalogItem]?
        var message: String?

        private let api: APIService
        private let debounce = Duration.milliseconds(300)

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var searchKey: String {
            "\(kind.rawValue)-\(trimmedQuery)"
        }

        private var trimmedQuery: String {
            query.trimmingCharacters(in: .whitespaces)
        }

        // MARK: - Requests

        func search() async {
            message = nil

            guard !trimmedQuery.isEmpty else {
                results = nil
                return
            }

            do {
                try await Task.sleep(for: debounce)
                results = try await api.search(kind: kind, query: trimmedQuery).results
            } catch let error as APIError where error.statusCode == 503 {
                results = []
                message = "search isn't available for this yet"
            } catch where !error.isCancellation {
                results = []
                message = error.localizedDescription
            } catch {}
        }

    }

}
