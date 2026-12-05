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
        var friends: [Friend] = []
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
            let fading = friends.filter { $0.ring == .outer }.count
            return [me?.user.college, "\(friends.count) friends", fading > 0 ? "\(fading) fading" : nil]
                .compactMap { $0 }
                .joined(separator: " · ")
        }

        var capsuleSend: Send? {
            me?.sends.first(where: \.locked)
        }

        var atmosphereTitle: String {
            "your atmosphere · \(layers.count) \(layers.count == 1 ? "layer" : "layers")"
        }

        var layers: [(kind: CatalogKind, items: [ShelfItem])] {
            let order: [CatalogKind] = [.music, .game, .show, .book]
            return order.compactMap { kind in
                let items = me?.shelf.filter { $0.item.kind == kind } ?? []
                return items.isEmpty ? nil : (kind, items)
            }
        }

        var moodTitle: String {
            "feeling \((mood ?? Mood.fallback).title)"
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
                async let fetchedFriends = try? api.fetchFriends().friends
                let fetched = try await api.fetchMe()
                me = fetched
                mood = fetched.user.mood
                friends = await fetchedFriends ?? []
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
        case mood

        var id: String {
            switch self {
            case .addItem:
                "addItem"
            case .editProfile:
                "editProfile"
            case .verdict(let send):
                "verdict-\(send.id)"
            case .mood:
                "mood"
            }
        }

    }

}
