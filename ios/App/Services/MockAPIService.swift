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

    // MARK: - Me

    func fetchMe() async throws -> MeResponse {
        try await fixture("me")
    }

    func addShelfItem(shelf: String, catalogId: Int) async throws -> ShelfItem {
        try await fixture("shelf_item")
    }

    func removeShelfItem(id: Int) async throws -> ShelfItem {
        try await fixture("shelf_item")
    }

    func setMood(_ mood: Mood) async throws -> User {
        try await fixture("user")
    }

    func uploadPhoto(_ data: Data) async throws -> User {
        try await fixture("user")
    }

    func updateProfile(name: String, college: String, city: String, timezone: String) async throws -> User {
        try await fixture("user")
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

    // MARK: - Sends

    func search(kind: CatalogKind, query: String) async throws -> SearchResponse {
        let response: SearchResponse = try await fixture("search")
        let results = response.results.filter { item in
            item.kind == kind && "\(item.title) \(item.subtitle ?? "")".localizedCaseInsensitiveContains(query)
        }
        return SearchResponse(results: results)
    }

    func createSend(receiverId: Int, catalogId: Int, note: String) async throws -> Send {
        try await fixture("send")
    }

    func setVerdict(sendId: Int, verdict: String) async throws -> Send {
        try await fixture("send")
    }

    // MARK: - Questions

    func answerQuestion(id: Int, text: String) async throws -> Question {
        try await fixture("question")
    }

    // MARK: - Feed

    func fetchFeed() async throws -> FeedResponse {
        try await fixture("feed")
    }

    func markFeedSeen() async throws -> FeedSeenResponse {
        try await fixture("feed_seen")
    }

    // MARK: - Check-ins

    func checkIn(friendId: Int, how: CheckInMethod) async throws -> CheckInResult {
        try await fixture("check_in")
    }

    // MARK: - Plans

    func addHomeDates(start: Date, end: Date) async throws -> HomeDate {
        try await fixture("home_date")
    }

    func fetchOverlaps() async throws -> OverlapsResponse {
        try await fixture("overlaps")
    }

    func createPlan(friendId: Int, title: String, date: Date) async throws -> Plan {
        try await fixture("plan")
    }

    func fetchPlans() async throws -> PlansResponse {
        try await fixture("plans")
    }

    func cancelPlan(id: Int) async throws -> Plan {
        try await fixture("plan")
    }

    // MARK: - Groups

    func fetchGroups() async throws -> GroupsResponse {
        try await fixture("groups")
    }

    func createGroup(name: String) async throws -> FriendGroup {
        try await fixture("group")
    }

    func addMember(groupId: Int, username: String) async throws -> FriendGroup {
        try await fixture("group")
    }

    func fetchPrompts(groupId: Int) async throws -> PromptsResponse {
        try await fixture("prompts")
    }

    func answerPrompt(promptId: Int, photo: Data?, audio: Data?) async throws -> Answer {
        try await fixture("answer")
    }

    func fetchEpisodes(groupId: Int) async throws -> EpisodesResponse {
        try await fixture("episodes")
    }

    // MARK: - Helpers

    private func fixture<Response: Decodable>(_ name: String) async throws -> Response {
        try await Task.sleep(for: delay)
        let url = Bundle.main.url(forResource: name, withExtension: "json")!
        return try decoder.decode(Response.self, from: Data(contentsOf: url))
    }

}
