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
        var pulseLabel = ""
        var page: FriendPageView.ViewModel?
        var focusedFriend: Friend?
        var focusPoint: CGPoint?
        var heroPoint: CGPoint?
        var isZoomed = false
        var isLanded = false
        var isPageVisible = false
        var isShowingCatchUp = false

        let socket: OrbitSocket

        private let api: APIService
        private let sessionStore: SessionStore
        private let pulseDuration = Duration.seconds(3)
        private var pulseTask: Task<Void, Never>?

        // MARK: - Init

        init(api: APIService = API.service, sessionStore: SessionStore = .shared, socket: OrbitSocket = .shared) {
            self.api = api
            self.sessionStore = sessionStore
            self.socket = socket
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

        var flight: FriendPageView.Flight? {
            page?.friend.map { friend in
                FriendPageView.Flight(
                    friend: friend,
                    origin: focusPoint,
                    isZoomed: isZoomed,
                    isLanded: isLanded,
                    isPageVisible: isPageVisible
                )
            }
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
            showPulse(on: friend, label: "\(friend.name.firstName) · pulse sent")
            Task {
                if let error = await socket.pulse(to: friend.id), pulsedFriend == friend {
                    pulseLabel = "\(friend.name.firstName) · \(error)"
                }
            }
        }

        // MARK: - Helpers

        func focus(_ friend: Friend, at point: CGPoint?, isFlipped: Bool) {
            let page = FriendPageView.ViewModel(friend: friend)
            page.isFlipped = isFlipped
            self.page = page
            focusPoint = point
            focusedFriend = point == nil ? nil : friend
        }

        func clearFocus() {
            page = nil
            focusedFriend = nil
            focusPoint = nil
            heroPoint = nil
            isLanded = false
        }

        func receivePulse(_ pulse: OrbitSocket.IncomingPulse) {
            guard let friend = friends?.first(where: { $0.id == pulse.from.id }) else { return }
            showPulse(on: friend, label: "\(friend.name.firstName) pulsed you")
        }

        private func showPulse(on friend: Friend, label: String) {
            pulseTask?.cancel()
            pulseLabel = label
            pulsedFriend = friend
            pulseTask = Task { [pulseDuration] in
                try? await Task.sleep(for: pulseDuration)
                if !Task.isCancelled {
                    pulsedFriend = nil
                }
            }
        }

        func friends(in ring: Ring) -> [Friend] {
            friends?.filter { $0.ring == ring } ?? []
        }

    }

}
