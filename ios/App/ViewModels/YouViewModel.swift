//
//  YouViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import Foundation
import Observation

extension YouView {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        private let sessionStore: SessionStore

        // MARK: - Init

        init(sessionStore: SessionStore = .shared) {
            self.sessionStore = sessionStore
        }

        // MARK: - Computed Properties

        var user: User? {
            sessionStore.session?.user
        }

        // MARK: - Helpers

        func logOut() {
            sessionStore.logOut()
        }

    }

}
