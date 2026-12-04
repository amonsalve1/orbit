//
//  HomeDatesSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/1/26.
//

import Foundation
import Observation

extension HomeDatesSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var start = Date.now
        var end = Date.now.addingTimeInterval(14 * 24 * 60 * 60)
        var errorMessage: String?
        var isSubmitting = false

        private let api: APIService

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            end >= start && !isSubmitting
        }

        // MARK: - Requests

        func submit() async -> HomeDate? {
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                return try await api.addHomeDates(start: start, end: end)
            } catch {
                errorMessage = error.localizedDescription
                return nil
            }
        }

    }

}
