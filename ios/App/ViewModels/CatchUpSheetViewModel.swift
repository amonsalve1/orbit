//
//  CatchUpSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation
import Observation

extension CatchUpSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var entries: [FeedEntry]?
        var errorMessage: String?
        var selectedPerson: UserSummary?

        private let api: APIService

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Requests

        func fetch() async {
            if entries == nil {
                errorMessage = nil
            }

            do {
                entries = try await api.fetchFeed().feed
            } catch where !error.isCancellation {
                errorMessage = error.localizedDescription
            } catch {}
        }

        // MARK: - Helpers

        func person(for entry: FeedEntry) -> UserSummary? {
            switch entry.kind {
            case .item:
                entry.user
            case .reply:
                entry.reply?.sender
            case .send:
                entry.send?.sender
            }
        }

        func text(for entry: FeedEntry) -> String {
            let name = person(for: entry)?.name ?? ""

            switch entry.kind {
            case .item:
                return "\(name) added \(entry.item?.item.title ?? "")"
            case .reply:
                return "\(name) replied to \(entry.item?.item.title ?? "")"
            case .send:
                return "\(name) sent you \(entry.send?.item.title ?? "")"
            }
        }

        func detailText(for entry: FeedEntry) -> String? {
            entry.reply?.text
        }

        func dateText(for entry: FeedEntry) -> String {
            DateFormatter.shortDate.string(from: entry.timestamp).lowercased()
        }

    }

}
