//
//  MockAPIService.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

final class MockAPIService: APIService {

    // MARK: - Properties

    private let decoder = JSONDecoder.orbit
    private let delay = Duration.milliseconds(400)

    // MARK: - Auth

    func register(name: String, username: String, password: String) async throws -> Session {
        try await fixture("session")
    }

    func login(username: String, password: String) async throws -> Session {
        try await fixture("session")
    }

    func refreshSession(refreshToken: String) async throws -> Session {
        try await fixture("session")
    }

    // MARK: - Friends

    func fetchFriends() async throws -> FriendsResponse {
        try await fixture("friends")
    }

    func sendFriendRequest(username: String) async throws -> Friendship {
        try await fixture("friendship")
    }

    func answerFriendRequest(friendshipId: Int, accepted: Bool) async throws -> Friendship {
        try await fixture("friendship")
    }

    func removeFriend(userId: Int) async throws -> Friendship {
        try await fixture("friendship")
    }

    // MARK: - Friend Page

    func fetchFriendPage(userId: Int) async throws -> FriendPage {
        try await fixture("friend_page")
    }

    func sendReply(itemId: Int, text: String) async throws -> Reply {
        try await fixture("reply")
    }

    // MARK: - Check-ins

    func checkIn(friendId: Int, how: CheckInMethod) async throws -> CheckInResult {
        try await fixture("check_in")
    }

    // MARK: - Helpers

    private func fixture<Response: Decodable>(_ name: String) async throws -> Response {
        try await Task.sleep(for: delay)
        let url = Bundle.main.url(forResource: name, withExtension: "json")!
        return try decoder.decode(Response.self, from: Data(contentsOf: url))
    }

}
