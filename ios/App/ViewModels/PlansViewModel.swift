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
            return "\(homeDate.startDate.shortDate) to \(homeDate.endDate.shortDate)"
        }

        var isConfirmingCancel: Bool {
            get { planToCancel != nil }
            set { if !newValue { planToCancel = nil } }
        }

        var isShowingAlert: Bool {
            get { alertMessage != nil }
            set { if !newValue { alertMessage = nil } }
        }

        private var maxDays: Int {
            overlaps?.map(\.days).max() ?? 1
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
            "\(overlap.start.shortDate) to \(overlap.end.shortDate)"
        }

        func barFraction(for overlap: OverlapEntry) -> Double {
            Double(overlap.days) / Double(max(maxDays, 1))
        }

        func dateText(for plan: Plan) -> String {
            plan.date?.shortDate ?? "no date yet"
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
