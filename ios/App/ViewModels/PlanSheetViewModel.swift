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

        private let maxDays = 20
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

        var dates: [Date] {
            let days = Calendar.current.dateComponents([.day], from: range.lowerBound, to: range.upperBound).day ?? 0
            return (0...min(days, maxDays)).compactMap {
                Calendar.current.date(byAdding: .day, value: $0, to: range.lowerBound)
            }
        }

        private var trimmedTitle: String {
            title.trimmingCharacters(in: .whitespaces)
        }

        // MARK: - Helpers

        func chipText(for date: Date) -> String {
            DateFormatter.chipDate.string(from: date).lowercased()
        }

        func isSelected(_ date: Date) -> Bool {
            Calendar.current.isDate(date, inSameDayAs: self.date)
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
