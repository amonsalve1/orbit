//
//  LiveAPIService.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

final class LiveAPIService: APIService {

    // MARK: - Properties

    private let decoder = JSONDecoder.orbit
    private let sessionStore = SessionStore.shared

    private var refreshTask: Task<Session, Error>?

    // MARK: - Auth

    func register(name: String, username: String, password: String) async throws -> Session {
        try await send(
            .post,
            "/api/register/",
            body: ["name": name, "username": username, "password": password],
            token: nil
        )
    }

    func login(username: String, password: String) async throws -> Session {
        try await send(
            .post,
            "/api/login/",
            body: ["username": username, "password": password],
            token: nil
        )
    }

    func refreshSession(refreshToken: String) async throws -> Session {
        try await send(.post, "/api/session/", token: refreshToken)
    }

    // MARK: - Me

    func fetchMe() async throws -> MeResponse {
        async let user: User = request(.get, "/api/me/")
        async let shelf: ShelfResponse = request(.get, "/api/shelf/")
        async let feed: FeedResponse = request(.get, "/api/feed/")
        let sends = try await feed.feed.compactMap(\.send)
        return try await MeResponse(sends: sends, shelf: shelf.items, user: user)
    }

    func addShelfItem(shelf: String, catalogId: Int) async throws -> ShelfItem {
        try await request(.post, "/api/shelf/", body: ["shelf": shelf, "catalog_id": catalogId])
    }

    func removeShelfItem(id: Int) async throws -> ShelfItem {
        try await request(.delete, "/api/shelf/\(id)/")
    }

    func setMood(_ mood: Mood) async throws -> User {
        try await request(.post, "/api/me/mood/", body: ["mood": mood.rawValue])
    }

    func uploadPhoto(_ data: Data) async throws -> User {
        try await upload(
            "/api/me/photo/",
            parts: [FilePart(name: "photo", filename: "photo.jpg", mimeType: "image/jpeg", data: data)]
        )
    }

    func updateProfile(name: String, college: String, city: String, timezone: String) async throws -> User {
        try await request(
            .post,
            "/api/me/",
            body: ["name": name, "college": college, "city": city, "timezone": timezone]
        )
    }

    // MARK: - Friends

    func fetchFriends() async throws -> FriendsResponse {
        try await request(.get, "/api/friends/")
    }

    func sendFriendRequest(username: String) async throws -> Friendship {
        try await request(.post, "/api/friends/", body: ["username": username])
    }

    func answerFriendRequest(friendshipId: Int, accepted: Bool) async throws -> Friendship {
        try await request(.post, "/api/friends/\(friendshipId)/", body: ["accepted": accepted])
    }

    func removeFriend(userId: Int) async throws -> Friendship {
        try await request(.delete, "/api/friends/\(userId)/")
    }

    // MARK: - Friend Page

    func fetchFriendPage(userId: Int) async throws -> FriendPage {
        try await request(.get, "/api/users/\(userId)/")
    }

    func sendReply(itemId: Int, text: String) async throws -> Reply {
        try await request(.post, "/api/shelf/\(itemId)/replies/", body: ["text": text])
    }

    // MARK: - Sends

    func search(kind: CatalogKind, query: String) async throws -> SearchResponse {
        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "kind", value: kind.rawValue),
            URLQueryItem(name: "q", value: query)
        ]
        let queryString = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B") ?? ""
        return try await request(.get, "/api/search/?\(queryString)")
    }

    func createSend(receiverId: Int, catalogId: Int, note: String) async throws -> Send {
        try await request(
            .post,
            "/api/sends/",
            body: ["receiver_id": receiverId, "catalog_id": catalogId, "note": note]
        )
    }

    func setVerdict(sendId: Int, verdict: String) async throws -> Send {
        try await request(.post, "/api/sends/\(sendId)/verdict/", body: ["verdict": verdict])
    }

    // MARK: - Questions

    func answerQuestion(id: Int, text: String) async throws -> Question {
        try await request(.post, "/api/questions/\(id)/answer/", body: ["text": text])
    }

    // MARK: - Feed

    func fetchFeed() async throws -> FeedResponse {
        try await request(.get, "/api/feed/")
    }

    func markFeedSeen() async throws -> FeedSeenResponse {
        try await request(.post, "/api/feed/seen/")
    }

    // MARK: - Check-ins

    func checkIn(friendId: Int, how: CheckInMethod) async throws -> CheckInResult {
        try await request(.post, "/api/checkins/", body: ["friend_id": friendId, "how": how.rawValue])
    }

    // MARK: - Plans

    func addHomeDates(start: Date, end: Date) async throws -> HomeDate {
        try await request(
            .post,
            "/api/home-dates/",
            body: [
                "start_date": DateFormatter.apiDate.string(from: start),
                "end_date": DateFormatter.apiDate.string(from: end)
            ]
        )
    }

    func fetchOverlaps() async throws -> OverlapsResponse {
        try await request(.get, "/api/overlaps/")
    }

    func createPlan(friendId: Int, title: String, date: Date) async throws -> Plan {
        try await request(
            .post,
            "/api/plans/",
            body: ["friend_id": friendId, "title": title, "date": DateFormatter.apiDate.string(from: date)]
        )
    }

    func fetchPlans() async throws -> PlansResponse {
        try await request(.get, "/api/plans/")
    }

    func cancelPlan(id: Int) async throws -> Plan {
        try await request(.delete, "/api/plans/\(id)/")
    }

    // MARK: - Groups

    func fetchGroups() async throws -> GroupsResponse {
        try await request(.get, "/api/groups/")
    }

    func createGroup(name: String) async throws -> FriendGroup {
        try await request(.post, "/api/groups/", body: ["name": name, "timezone": TimeZone.current.identifier])
    }

    func addMember(groupId: Int, username: String) async throws -> FriendGroup {
        try await request(.post, "/api/groups/\(groupId)/members/", body: ["username": username])
    }

    func fetchPrompts(groupId: Int) async throws -> PromptsResponse {
        try await request(.get, "/api/groups/\(groupId)/prompts/")
    }

    func answerPrompt(promptId: Int, photo: Data?, audio: Data?) async throws -> Answer {
        var parts: [FilePart] = []

        if let photo {
            parts.append(FilePart(name: "photo", filename: "photo.jpg", mimeType: "image/jpeg", data: photo))
        }

        if let audio {
            parts.append(FilePart(name: "audio", filename: "audio.m4a", mimeType: "audio/mp4", data: audio))
        }

        return try await upload("/api/prompts/\(promptId)/answers/", parts: parts)
    }

    func fetchEpisodes(groupId: Int) async throws -> EpisodesResponse {
        try await request(.get, "/api/groups/\(groupId)/episodes/")
    }

    // MARK: - Helpers

    private func request<Response: Decodable>(
        _ method: HTTPMethod,
        _ path: String,
        body: [String: Any]? = nil
    ) async throws -> Response {
        do {
            return try await send(method, path, body: body, token: sessionStore.session?.sessionToken)
        } catch let error as APIError where error.statusCode == 401 {
            return try await send(method, path, body: body, token: renewSession())
        }
    }

    private func upload<Response: Decodable>(_ path: String, parts: [FilePart]) async throws -> Response {
        do {
            return try await sendParts(path, parts: parts, token: sessionStore.session?.sessionToken)
        } catch let error as APIError where error.statusCode == 401 {
            return try await sendParts(path, parts: parts, token: renewSession())
        }
    }

    private func renewSession() async throws -> String {
        if let refreshTask {
            return try await refreshTask.value.sessionToken
        }

        guard let refreshToken = sessionStore.session?.refreshToken else {
            sessionStore.logOut()
            throw APIError(statusCode: 401, data: Data())
        }

        let task = Task {
            do {
                let session = try await refreshSession(refreshToken: refreshToken)
                sessionStore.save(session)
                return session
            } catch {
                sessionStore.logOut()
                throw error
            }
        }
        refreshTask = task
        defer { refreshTask = nil }

        return try await task.value.sessionToken
    }

    private func send<Response: Decodable>(
        _ method: HTTPMethod,
        _ path: String,
        body: [String: Any]? = nil,
        token: String?
    ) async throws -> Response {
        var request = URLRequest(url: URL(string: Config.baseURL + path)!)
        request.httpMethod = method.rawValue

        if let body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        return try await perform(request, token: token)
    }

    private func sendParts<Response: Decodable>(
        _ path: String,
        parts: [FilePart],
        token: String?
    ) async throws -> Response {
        let boundary = UUID().uuidString
        var request = URLRequest(url: URL(string: Config.baseURL + path)!)
        request.httpMethod = HTTPMethod.post.rawValue
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        for part in parts {
            body.append(Data("--\(boundary)\r\n".utf8))
            let disposition = "form-data; name=\"\(part.name)\"; filename=\"\(part.filename)\""
            body.append(Data("Content-Disposition: \(disposition)\r\n".utf8))
            body.append(Data("Content-Type: \(part.mimeType)\r\n\r\n".utf8))
            body.append(part.data)
            body.append(Data("\r\n".utf8))
        }
        body.append(Data("--\(boundary)--\r\n".utf8))
        request.httpBody = body

        return try await perform(request, token: token)
    }

    private func perform<Response: Decodable>(_ request: URLRequest, token: String?) async throws -> Response {
        var request = request

        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0

        guard (200..<300).contains(statusCode) else {
            throw APIError(statusCode: statusCode, data: data)
        }

        return try decoder.decode(Response.self, from: data)
    }

}

private struct FilePart {

    let name: String
    let filename: String
    let mimeType: String
    let data: Data

}

private enum HTTPMethod: String {

    case delete = "DELETE"
    case get = "GET"
    case post = "POST"

}
