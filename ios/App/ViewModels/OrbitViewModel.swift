//
//  OrbitViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/29/26.
//

import CoreGraphics
import Foundation
import Observation

extension OrbitView {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var friends: [Friend]?
        var errorMessage: String?
        var pulseMessage: String?
        var focusedFriend: Friend?
        var focusPoint: CGPoint = .zero
        var isZoomed = false
        var isPageVisible = false
        var isShowingCatchUp = false

        private let api: APIService
        private let pulseDuration = Duration.seconds(2)

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var signalFriend: Friend? {
            friends?
                .filter { ($0.signalDays ?? 0) >= 10 }
                .max { ($0.signalDays ?? 0) < ($1.signalDays ?? 0) }
        }

        var newCount: Int {
            friends?.filter(\.hasNew).count ?? 0
        }

        // MARK: - Requests

        func fetchFriends() async {
            if friends == nil {
                errorMessage = nil
            }

            do {
                friends = try await api.fetchFriends().friends
            } catch where !error.isCancellation {
                errorMessage = error.localizedDescription
            } catch {}
        }

        func closeCatchUp() async {
            _ = try? await api.markFeedSeen()
            await fetchFriends()
        }

        func sendPulse(to friend: Friend) async {
            pulseMessage = "pulse sent to \(friend.name)"
            try? await Task.sleep(for: pulseDuration)
            pulseMessage = nil
        }

        // MARK: - Helpers

        func friends(in ring: Ring) -> [Friend] {
            friends?.filter { $0.ring == ring } ?? []
        }

    }

}
