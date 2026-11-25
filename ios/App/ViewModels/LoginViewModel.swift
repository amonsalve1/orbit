//
//  LoginViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import Foundation
import Observation

extension LoginView {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var mode: Mode = .login
        var name = ""
        var username = ""
        var password = ""
        var errorMessage: String?
        var isSubmitting = false

        private let api: APIService
        private let sessionStore: SessionStore

        // MARK: - Init

        init(api: APIService = API.service, sessionStore: SessionStore = .shared) {
            self.api = api
            self.sessionStore = sessionStore
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            let fieldsFilled = !trimmedUsername.isEmpty && !password.isEmpty
            let nameFilled = mode == .login || !trimmedName.isEmpty
            return fieldsFilled && nameFilled && !isSubmitting
        }

        var submitTitle: String {
            mode == .login ? "log in" : "create account"
        }

        var switchTitle: String {
            mode == .login ? "create an account" : "i already have an account"
        }

        private var trimmedName: String {
            name.trimmingCharacters(in: .whitespaces)
        }

        private var trimmedUsername: String {
            username.trimmingCharacters(in: .whitespaces)
        }

        // MARK: - Requests

        func submit() async {
            guard canSubmit else { return }

            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                let session = switch mode {
                case .login:
                    try await api.login(username: trimmedUsername, password: password)
                case .register:
                    try await api.register(name: trimmedName, username: trimmedUsername, password: password)
                }
                sessionStore.save(session)
            } catch {
                errorMessage = error.localizedDescription
            }
        }

        // MARK: - Helpers

        func switchMode() {
            mode = mode == .login ? .register : .login
            errorMessage = nil
        }

    }

    enum Mode {

        case login
        case register

    }

}
