//
//  PlansViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/1/26.
//

import Foundation
import Observation

extension PlansView {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var overlaps: [OverlapEntry]?
        var plans: [Plan]?
        var homeDate: HomeDate?
        var errorMessage: String?
        var alertMessage: String?
        var planToCancel: Plan?
        var sheet: Sheet?

        private let api: APIService

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var isLoaded: Bool {
            overlaps != nil && plans != nil
        }

        var homeText: String {
            guard let homeDate else { return "add the dates you're home" }
            return "home · \(homeDate.startDate.shortDate) - \(homeDate.endDate.shortDate)"
        }

        var countdownText: String {
            guard let days = daysUntilHome else { return "T-?D" }
            return "T-\(max(days, 0))D"
        }

        var countdownProgress: Double {
            guard let days = daysUntilHome else { return 0 }
            return min(max(1 - Double(days) / 60, 0), 1)
        }

        var chartRows: [LaunchChart.Row] {
            (overlaps ?? []).map { overlap in
                LaunchChart.Row(
                    id: overlap.id,
                    name: overlap.friend.name.split(separator: " ").first.map(String.init) ?? overlap.friend.name,
                    span: fraction(overlap.start)...fraction(overlap.end)
                )
            }
        }

        var homeSpan: ClosedRange<Double> {
            guard let homeRange else { return 0...1 }
            return fraction(homeRange.lowerBound)...fraction(homeRange.upperBound)
        }

        var homeStartText: String {
            homeRange.map { DateFormatter.chartDate.string(from: $0.lowerBound) } ?? ""
        }

        var homeEndText: String {
            homeRange.map { DateFormatter.chartDate.string(from: $0.upperBound) } ?? ""
        }

        private var daysUntilHome: Int? {
            guard let start = homeDate.flatMap({ DateFormatter.apiDate.date(from: $0.startDate) }) else { return nil }
            return Calendar.current.dateComponents([.day], from: .now, to: start).day
        }

        private var homeRange: ClosedRange<Date>? {
            if let homeDate,
               let start = DateFormatter.apiDate.date(from: homeDate.startDate),
               let end = DateFormatter.apiDate.date(from: homeDate.endDate) {
                return start...max(start, end)
            }
            let dates = overlapDates
            guard let first = dates.min(), let last = dates.max() else { return nil }
            return first...last
        }

        private var overlapDates: [Date] {
            (overlaps ?? [])
                .flatMap { [$0.start, $0.end] }
                .compactMap { DateFormatter.apiDate.date(from: $0) }
        }

        private var chartRange: ClosedRange<Date>? {
            let dates = overlapDates
            let bounds = dates + [homeRange?.lowerBound, homeRange?.upperBound].compactMap { $0 }
            guard let first = bounds.min(), let last = bounds.max(), first < last else { return nil }
            return first...last
        }

        var isConfirmingCancel: Bool {
            get { planToCancel != nil }
            set { if !newValue { planToCancel = nil } }
        }

        var isShowingAlert: Bool {
            get { alertMessage != nil }
            set { if !newValue { alertMessage = nil } }
        }

        // MARK: - Requests

        func fetch() async {
            if !isLoaded {
                errorMessage = nil
            }

            do {
                async let overlapsResponse = api.fetchOverlaps()
                async let plansResponse = api.fetchPlans()
                let (fetchedOverlaps, fetchedPlans) = try await (overlapsResponse, plansResponse)
                overlaps = fetchedOverlaps.overlaps
                plans = fetchedPlans.plans
            } catch where !error.isCancellation {
                if isLoaded {
                    alertMessage = error.localizedDescription
                } else {
                    errorMessage = error.localizedDescription
                }
            } catch {}
        }

        func saveHomeDate(_ homeDate: HomeDate) async {
            self.homeDate = homeDate
            await fetch()
        }

        func cancel(_ plan: Plan) async {
            do {
                _ = try await api.cancelPlan(id: plan.id)
                await fetch()
            } catch {
                alertMessage = error.localizedDescription
            }
        }

        // MARK: - Helpers

        func rangeText(for overlap: OverlapEntry) -> String {
            "\(overlap.start.shortDate) - \(overlap.end.shortDate)"
        }

        func windowText(for overlap: OverlapEntry) -> String {
            "\(overlap.friend.name) · \(overlap.days) days"
        }

        func planText(for plan: Plan) -> String {
            "\(plan.title) · \(plan.date?.shortDate ?? "no date yet")"
        }

        private func fraction(_ text: String) -> Double {
            DateFormatter.apiDate.date(from: text).map(fraction) ?? 0
        }

        private func fraction(_ date: Date) -> Double {
            guard let chartRange else { return 0 }
            let total = chartRange.upperBound.timeIntervalSince(chartRange.lowerBound)
            return date.timeIntervalSince(chartRange.lowerBound) / total
        }

    }

    enum Sheet: Identifiable {

        case homeDates
        case plan(OverlapEntry)

        var id: String {
            switch self {
            case .homeDates:
                "homeDates"
            case .plan(let overlap):
                "plan-\(overlap.id)"
            }
        }

    }

}
