//
//  LiveAPIService.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

final class LiveAPIService: APIService {

    // MARK: - Properties

    var sessionToken: String?

    private let decoder = JSONDecoder.orbit

    // MARK: - Auth

    func register(name: String, username: String, password: String) async throws -> Session {
        try await request(
            .post,
            "/api/register/",
            body: ["name": name, "username": username, "password": password],
            authorized: false
        )
    }

    func login(username: String, password: String) async throws -> Session {
        try await request(
            .post,
            "/api/login/",
            body: ["username": username, "password": password],
            authorized: false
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

    // MARK: - Helpers

    private func request<Response: Decodable>(
        _ method: HTTPMethod,
        _ path: String,
        body: [String: Any]? = nil,
        authorized: Bool = true
    ) async throws -> Response {
        var request = URLRequest(url: URL(string: Config.baseURL + path)!)
        request.httpMethod = method.rawValue

        if let body {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        if authorized, let sessionToken {
            request.setValue("Bearer \(sessionToken)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0

        guard (200..<300).contains(statusCode) else {
            throw APIError(statusCode: statusCode, data: data)
        }

        return try decoder.decode(Response.self, from: data)
    }

}

private enum HTTPMethod: String {

    case delete = "DELETE"
    case get = "GET"
    case post = "POST"

}
