//
//  SearchSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import Foundation
import Observation

extension SearchSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var kind: CatalogKind = .music
        var query = ""
        var phase: Phase = .idle
        var selected: CatalogItem?
        var note = ""
        var isSubmitting = false
        var errorMessage: String?

        let mode: Mode
        let kinds: [CatalogKind] = [.music, .book, .game, .show]

        private var shelf: [ShelfItem] = []
        private var feed: [FeedEntry] = []
        private let api: APIService
        private let debounce = Duration.milliseconds(300)
        private let minimumQuery = 2
        private let shelfName = "lately"

        // MARK: - Init

        init(mode: Mode, api: APIService = API.service) {
            self.mode = mode
            self.api = api
        }

        // MARK: - Computed Properties

        var title: String {
            switch mode {
            case .send(_, let name):
                "SEND \(name.uppercased()) A CAPSULE"
            case .add:
                "ADD TO YOUR ATMOSPHERE"
            }
        }

        var prompt: String {
            "search \(kind.searchTitle)"
        }

        var searchKey: String {
            "\(kind.rawValue)|\(trimmedQuery)"
        }

        var isSending: Bool {
            if case .send = mode { return true }
            return false
        }

        var shelfItems: [CatalogItem] {
            shelf.map(\.item).filter { $0.kind == kind }
        }

        var friendPicks: [FriendPick] {
            feed.compactMap { entry in
                guard entry.kind == .item, let item = entry.item?.item, item.kind == kind, let user = entry.user else {
                    return nil
                }
                return FriendPick(
                    item: item,
                    name: user.name,
                    photo: user.avatarUrl,
                    detail: "\(user.name.firstName) added this, \(ago(entry.timestamp))"
                )
            }
        }

        var emptyTitle: String {
            "nothing for \"\(trimmedQuery)\""
        }

        var unavailableTitle: String {
            "\(kind.searchTitle) search isn't set up yet"
        }

        var actionTitle: String {
            switch mode {
            case .send(_, let name):
                "send to \(name.lowercased())"
            case .add:
                "add to \(selected?.kind.layerTitle.lowercased() ?? kind.layerTitle.lowercased())"
            }
        }

        private var trimmedQuery: String {
            query.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // MARK: - Requests

        func loadSuggestions() async {
            async let me = try? api.fetchMe()
            async let feedResponse = try? api.fetchFeed()
            shelf = await me?.shelf ?? []
            feed = await feedResponse?.feed ?? []
        }

        func search() async {
            guard trimmedQuery.count >= minimumQuery else {
                phase = .idle
                return
            }

            phase = .loading

            do {
                try await Task.sleep(for: debounce)
                let results = try await api.search(kind: kind, query: trimmedQuery).results
                phase = results.isEmpty ? .empty : .results(results)
            } catch let error as APIError where error.statusCode == 503 {
                phase = .unavailable
            } catch where !error.isCancellation {
                phase = .failed(error.localizedDescription)
            } catch {}
        }

        func submit() async -> Bool {
            guard let selected else { return false }
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                switch mode {
                case .send(let receiverId, _):
                    _ = try await api.createSend(
                        receiverId: receiverId,
                        catalogId: selected.id,
                        note: note.trimmingCharacters(in: .whitespacesAndNewlines)
                    )
                case .add:
                    _ = try await api.addShelfItem(shelf: shelfName, catalogId: selected.id)
                }
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

        // MARK: - Helpers

        private func ago(_ date: Date) -> String {
            let minutes = max(Int(Date.now.timeIntervalSince(date) / 60), 1)

            switch minutes {
            case ..<60:
                return "\(minutes)m"
            case ..<1440:
                return "\(minutes / 60)h"
            default:
                return "\(minutes / 1440)d"
            }
        }

    }

    enum Mode: Hashable {

        case send(receiverId: Int, name: String)
        case add

    }

    enum Phase: Equatable {

        case idle
        case loading
        case results([CatalogItem])
        case empty
        case unavailable
        case failed(String)

    }

    struct FriendPick: Identifiable, Hashable {

        let item: CatalogItem
        let name: String
        let photo: String?
        let detail: String

        var id: String {
            "\(item.id)-\(name)"
        }

    }

}
