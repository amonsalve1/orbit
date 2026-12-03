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

        var me: MeResponse?
        var mood: Mood?
        var errorMessage: String?
        var alertMessage: String?
        var sheet: Sheet?

        private let api: APIService
        private let sessionStore: SessionStore

        // MARK: - Init

        init(api: APIService = API.service, sessionStore: SessionStore = .shared) {
            self.api = api
            self.sessionStore = sessionStore
        }

        // MARK: - Computed Properties

        var detailText: String {
            [me?.user.college, me?.user.city]
                .compactMap { $0 }
                .joined(separator: " · ")
        }

        var isShowingAlert: Bool {
            get { alertMessage != nil }
            set { if !newValue { alertMessage = nil } }
        }

        // MARK: - Requests

        func fetch() async {
            if me == nil {
                errorMessage = nil
            }

            do {
                let fetched = try await api.fetchMe()
                me = fetched
                mood = fetched.user.mood
            } catch where !error.isCancellation {
                if me == nil {
                    errorMessage = error.localizedDescription
                } else {
                    alertMessage = error.localizedDescription
                }
            } catch {}
        }

        func setMood(_ newMood: Mood) async {
            let previous = mood
            mood = newMood

            do {
                _ = try await api.setMood(newMood)
            } catch {
                mood = previous
                alertMessage = error.localizedDescription
            }
        }

        func remove(_ shelfItem: ShelfItem) async {
            do {
                _ = try await api.removeShelfItem(id: shelfItem.id)
                await fetch()
            } catch {
                alertMessage = error.localizedDescription
            }
        }

        // MARK: - Helpers

        func logOut() {
            sessionStore.logOut()
        }

    }

    enum Sheet: Identifiable {

        case addItem
        case editProfile(User)
        case verdict(Send)

        var id: String {
            switch self {
            case .addItem:
                "addItem"
            case .editProfile:
                "editProfile"
            case .verdict(let send):
                "verdict-\(send.id)"
            }
        }

    }

}
