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

    // MARK: - Me

    func fetchMe() async throws -> MeResponse
    func addShelfItem(shelf: String, catalogId: Int) async throws -> ShelfItem
    func removeShelfItem(id: Int) async throws -> ShelfItem
    func setMood(_ mood: Mood) async throws -> User
    func uploadPhoto(_ data: Data) async throws -> User
    func updateProfile(name: String, college: String, city: String, timezone: String) async throws -> User

    // MARK: - Friends

    func fetchFriends() async throws -> FriendsResponse
    func sendFriendRequest(username: String) async throws -> Friendship
    func answerFriendRequest(friendshipId: Int, accepted: Bool) async throws -> Friendship
    func removeFriend(userId: Int) async throws -> Friendship

    // MARK: - Friend Page

    func fetchFriendPage(userId: Int) async throws -> FriendPage
    func sendReply(itemId: Int, text: String) async throws -> Reply

    // MARK: - Sends

    func search(kind: CatalogKind, query: String) async throws -> SearchResponse
    func createSend(receiverId: Int, catalogId: Int, note: String) async throws -> Send
    func setVerdict(sendId: Int, verdict: String) async throws -> Send

    // MARK: - Questions

    func answerQuestion(id: Int, text: String) async throws -> Question

    // MARK: - Feed

    func fetchFeed() async throws -> FeedResponse
    func markFeedSeen() async throws -> FeedSeenResponse

    // MARK: - Check-ins

    func checkIn(friendId: Int, how: CheckInMethod) async throws -> CheckInResult

    // MARK: - Plans

    func addHomeDates(start: Date, end: Date) async throws -> HomeDate
    func fetchOverlaps() async throws -> OverlapsResponse
    func createPlan(friendId: Int, title: String, date: Date) async throws -> Plan
    func fetchPlans() async throws -> PlansResponse
    func cancelPlan(id: Int) async throws -> Plan

    // MARK: - Groups

    func fetchGroups() async throws -> GroupsResponse
    func createGroup(name: String) async throws -> FriendGroup
    func addMember(groupId: Int, username: String) async throws -> FriendGroup
    func fetchPrompts(groupId: Int) async throws -> PromptsResponse
    func answerPrompt(promptId: Int, photo: Data?, audio: Data?) async throws -> Answer
    func fetchEpisodes(groupId: Int) async throws -> EpisodesResponse

}
