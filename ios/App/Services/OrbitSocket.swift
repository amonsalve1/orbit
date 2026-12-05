//
//  OrbitSocket.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import Foundation
import Observation

@Observable
final class OrbitSocket {

    // MARK: - Properties

    static let shared = OrbitSocket()

    private(set) var isConnected = false
    private(set) var incomingPulse: IncomingPulse?
    private(set) var presenceCount = 0

    private let sessionStore: SessionStore
    private let heartbeatInterval = Duration.seconds(20)
    private let retryDelay = Duration.seconds(5)
    private let ackTimeout = Duration.seconds(8)
    private let offlineMessage = "not connected"
    private let timeoutMessage = "no answer from orbit"

    private var socket: URLSessionWebSocketTask?
    private var loop: Task<Void, Never>?
    private var heartbeat: Task<Void, Never>?
    private var nextAck = 0
    private var acks: [Int: CheckedContinuation<String?, Never>] = [:]

    // MARK: - Init

    init(sessionStore: SessionStore = .shared) {
        self.sessionStore = sessionStore
    }

    // MARK: - Requests

    func start() {
        guard !Config.usesMock, !Config.isPreview, loop == nil else { return }
        loop = Task { await run() }
    }

    func stop() {
        loop?.cancel()
        loop = nil
        socket?.cancel(with: .goingAway, reason: nil)
        disconnected()
    }

    func pulse(to userId: Int) async -> String? {
        guard !Config.usesMock else { return nil }
        guard isConnected else { return offlineMessage }

        nextAck += 1
        let id = nextAck
        let timeout = Task { [ackTimeout] in
            try? await Task.sleep(for: ackTimeout)
            resolve(id, error: timeoutMessage)
        }
        let error = await withCheckedContinuation { continuation in
            acks[id] = continuation
            send("42\(id)" + json(["pulse", ["to": userId]]))
        }
        timeout.cancel()
        return error
    }

    // MARK: - Connection

    private func run() async {
        while !Task.isCancelled {
            if let token = sessionStore.session?.sessionToken, let url {
                await connect(url: url, token: token)
            }
            try? await Task.sleep(for: retryDelay)
        }
    }

    private func connect(url: URL, token: String) async {
        let socket = URLSession.shared.webSocketTask(with: url)
        self.socket = socket
        socket.resume()

        do {
            while !Task.isCancelled {
                if case .string(let text) = try await socket.receive() {
                    handle(text, token: token)
                }
            }
        } catch {}

        disconnected()
    }

    private func disconnected() {
        isConnected = false
        heartbeat?.cancel()
        heartbeat = nil
        socket = nil
        for id in acks.keys {
            resolve(id, error: offlineMessage)
        }
    }

    private func startHeartbeat() {
        heartbeat?.cancel()
        heartbeat = Task { [heartbeatInterval] in
            while !Task.isCancelled {
                try? await Task.sleep(for: heartbeatInterval)
                send("42" + json(["heartbeat"]))
            }
        }
    }

    // MARK: - Packets

    private func handle(_ text: String, token: String) {
        switch text.first {
        case "0":
            send("40" + json(["token": token]))
        case "1":
            socket?.cancel(with: .normalClosure, reason: nil)
        case "2":
            send("3")
        case "4":
            handlePacket(text.dropFirst())
        default:
            break
        }
    }

    private func handlePacket(_ packet: Substring) {
        let body = packet.dropFirst()

        switch packet.first {
        case "0":
            isConnected = true
            startHeartbeat()
        case "2":
            handleEvent(body)
        case "3":
            handleAck(body)
        case "4":
            socket?.cancel(with: .normalClosure, reason: nil)
        default:
            break
        }
    }

    private func handleEvent(_ body: Substring) {
        guard let array = parse(body) as? [Any], let name = array.first as? String else { return }
        let payload = array.dropFirst().first as? [String: Any]

        switch name {
        case "pulse":
            if let from = payload?["from"], let user = decode(UserSummary.self, from: from) {
                incomingPulse = IncomingPulse(from: user)
            }
        case "presence":
            presenceCount += 1
        default:
            break
        }
    }

    private func handleAck(_ body: Substring) {
        let digits = body.prefix { $0.isNumber }
        guard let id = Int(digits) else { return }
        let reply = (parse(body.dropFirst(digits.count)) as? [Any])?.first as? [String: Any]
        resolve(id, error: reply?["error"] as? String)
    }

    // MARK: - Helpers

    private var url: URL? {
        guard var components = URLComponents(string: Config.baseURL) else { return nil }
        components.scheme = components.scheme == "https" ? "wss" : "ws"
        components.path = "/socket.io/"
        components.queryItems = [
            URLQueryItem(name: "EIO", value: "4"),
            URLQueryItem(name: "transport", value: "websocket")
        ]
        return components.url
    }

    private func resolve(_ id: Int, error: String?) {
        acks.removeValue(forKey: id)?.resume(returning: error)
    }

    private func send(_ text: String) {
        guard let socket else { return }
        Task { try? await socket.send(.string(text)) }
    }

    private func json(_ object: Any) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: object) else { return "" }
        return String(decoding: data, as: UTF8.self)
    }

    private func parse(_ text: Substring) -> Any? {
        try? JSONSerialization.jsonObject(with: Data(text.utf8))
    }

    private func decode<Value: Decodable>(_ type: Value.Type, from object: Any) -> Value? {
        guard let data = try? JSONSerialization.data(withJSONObject: object) else { return nil }
        return try? JSONDecoder.orbit.decode(type, from: data)
    }

}

extension OrbitSocket {

    struct IncomingPulse: Equatable, Identifiable {

        let id = UUID()
        let from: UserSummary

    }

}
