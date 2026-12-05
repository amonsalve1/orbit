//
//  FriendsViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import Foundation
import Observation

extension FriendsView {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var friends: FriendsResponse?
        var errorMessage: String?
        var alertMessage: String?
        var sheet: Sheet?
        var friendToRemove: Friend?
        var selectedFriend: Friend?
        var query = ""

        private let api: APIService

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var requests: [FriendRequest] {
            friends?.requests ?? []
        }

        var hereNow: [Friend] {
            friends?.friends.filter(\.hereNow) ?? []
        }

        var everyone: [Friend] {
            friends?.friends.filter { !$0.hereNow && matches($0) } ?? []
        }

        var isEmpty: Bool {
            requests.isEmpty && hereNow.isEmpty && everyone.isEmpty
        }

        var isConfirmingRemoval: Bool {
            get { friendToRemove != nil }
            set { if !newValue { friendToRemove = nil } }
        }

        var isShowingAlert: Bool {
            get { alertMessage != nil }
            set { if !newValue { alertMessage = nil } }
        }

        // MARK: - Requests

        private func matches(_ friend: Friend) -> Bool {
            let search = query.trimmingCharacters(in: .whitespaces).lowercased().replacingOccurrences(of: "@", with: "")
            return search.isEmpty || friend.name.lowercased().contains(search) || friend.username.contains(search)
        }

        func fetchFriends() async {
            if friends == nil {
                errorMessage = nil
            }

            do {
                friends = try await api.fetchFriends()
            } catch where !error.isCancellation {
                if friends == nil {
                    errorMessage = error.localizedDescription
                } else {
                    alertMessage = error.localizedDescription
                }
            } catch {}
        }

        func answer(_ request: FriendRequest, accepted: Bool) async {
            do {
                _ = try await api.answerFriendRequest(friendshipId: request.id, accepted: accepted)
                await fetchFriends()
            } catch {
                alertMessage = error.localizedDescription
            }
        }

        func remove(_ friend: Friend) async {
            do {
                _ = try await api.removeFriend(userId: friend.id)
                await fetchFriends()
            } catch {
                alertMessage = error.localizedDescription
            }
        }

    }

    enum Sheet: Identifiable {

        case addFriend
        case checkIn(Friend)

        var id: String {
            switch self {
            case .addFriend:
                "addFriend"
            case .checkIn(let friend):
                "checkIn-\(friend.id)"
            }
        }

    }

}
