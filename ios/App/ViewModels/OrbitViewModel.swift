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
        var pulsedFriend: Friend?
        var focusedFriend: Friend?
        var focusPoint: CGPoint = .zero
        var isZoomed = false
        var isPageVisible = false
        var isShowingCatchUp = false

        private let api: APIService
        private let sessionStore: SessionStore
        private let pulseDuration = Duration.seconds(3)
        private var pulseTask: Task<Void, Never>?

        // MARK: - Init

        init(api: APIService = API.service, sessionStore: SessionStore = .shared) {
            self.api = api
            self.sessionStore = sessionStore
        }

        // MARK: - Computed Properties

        var signalFriend: Friend? {
            friends?
                .filter { ($0.signalDays ?? 0) >= 10 }
                .max { ($0.signalDays ?? 0) < ($1.signalDays ?? 0) }
        }

        var myMood: Mood {
            sessionStore.session?.user.mood ?? Mood.fallback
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

        func sendPulse(to friend: Friend) {
            pulseTask?.cancel()
            pulsedFriend = friend
            pulseTask = Task { [pulseDuration] in
                try? await Task.sleep(for: pulseDuration)
                if !Task.isCancelled {
                    pulsedFriend = nil
                }
            }
        }

        // MARK: - Helpers

        func pulseText(for friend: Friend) -> String {
            "\(friend.name.firstName) · pulse sent"
        }

        func friends(in ring: Ring) -> [Friend] {
            friends?.filter { $0.ring == ring } ?? []
        }

    }

}
