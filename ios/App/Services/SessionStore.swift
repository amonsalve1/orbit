//
//  SessionStore.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/24/26.
//

import Foundation
import Observation

@Observable
final class SessionStore {

    // MARK: - Properties

    static let shared = SessionStore()

    private(set) var session: Session?

    private let key = "session"

    // MARK: - Init

    private init() {
        session = Keychain.load(key).flatMap { try? JSONDecoder().decode(Session.self, from: $0) }
    }

    // MARK: - Requests

    func save(_ session: Session) {
        self.session = session
        if let data = try? JSONEncoder().encode(session) {
            Keychain.save(data, for: key)
        }
    }

    func logOut() {
        session = nil
        Keychain.delete(key)
    }

}
