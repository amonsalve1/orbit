//
//  PlanSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/1/26.
//

import Foundation
import Observation

extension PlanSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var title = ""
        var date: Date
        var errorMessage: String?
        var isSubmitting = false

        let range: ClosedRange<Date>

        private let friendId: Int
        private let api: APIService

        // MARK: - Init

        init(friendId: Int, start: String, end: String, api: APIService = API.service) {
            let startDate = DateFormatter.apiDate.date(from: start) ?? .now
            let endDate = DateFormatter.apiDate.date(from: end) ?? startDate
            self.range = startDate...max(startDate, endDate)
            self.date = startDate
            self.friendId = friendId
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            !trimmedTitle.isEmpty && !isSubmitting
        }

        private var trimmedTitle: String {
            title.trimmingCharacters(in: .whitespaces)
        }

        // MARK: - Requests

        func submit() async -> Bool {
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                _ = try await api.createPlan(friendId: friendId, title: trimmedTitle, date: date)
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

    }

}
