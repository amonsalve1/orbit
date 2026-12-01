//
//  APIService.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

protocol APIService {

    // MARK: - Auth

    func register(name: String, username: String, password: String) async throws -> Session
    func login(username: String, password: String) async throws -> Session
    func refreshSession(refreshToken: String) async throws -> Session

    // MARK: - Friends

    func fetchFriends() async throws -> FriendsResponse
    func sendFriendRequest(username: String) async throws -> Friendship
    func answerFriendRequest(friendshipId: Int, accepted: Bool) async throws -> Friendship
    func removeFriend(userId: Int) async throws -> Friendship

    // MARK: - Friend Page

    func fetchFriendPage(userId: Int) async throws -> FriendPage
    func sendReply(itemId: Int, text: String) async throws -> Reply

    // MARK: - Check-ins

    func checkIn(friendId: Int, how: CheckInMethod) async throws -> CheckInResult

}
