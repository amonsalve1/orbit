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
        var alertMessage: String?
        var selectedPerson: UserSummary?
        var selection: String?
        var replyText = ""
        var isSending = false
        var sentIds: Set<String> = []

        private let api: APIService

        // MARK: - Init

        init(api: APIService = API.service) {
            self.api = api
        }

        // MARK: - Computed Properties

        var headerText: String {
            guard let entries, !entries.isEmpty else { return "CATCH UP" }
            let index = (entries.firstIndex { $0.id == selection } ?? 0) + 1
            return "TRANSMISSION \(index) of \(entries.count)"
        }

        var isShowingAlert: Bool {
            get { alertMessage != nil }
            set { if !newValue { alertMessage = nil } }
        }

        var canSend: Bool {
            !trimmedReply.isEmpty && !isSending
        }

        private var trimmedReply: String {
            replyText.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // MARK: - Requests

        func fetch() async {
            if entries == nil {
                errorMessage = nil
            }

            do {
                let feed = try await api.fetchFeed().feed
                entries = feed
                selection = selection ?? feed.first?.id
            } catch where !error.isCancellation {
                errorMessage = error.localizedDescription
            } catch {}
        }

        func sendReply(to entry: FeedEntry) async {
            guard let itemId = entry.item?.id, canSend else { return }
            isSending = true
            defer { isSending = false }

            do {
                _ = try await api.sendReply(itemId: itemId, text: trimmedReply)
                replyText = ""
                sentIds.insert(entry.id)
            } catch {
                alertMessage = error.localizedDescription
            }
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

        func catalogItem(for entry: FeedEntry) -> CatalogItem? {
            entry.send?.item ?? entry.item?.item
        }

        func isLocked(_ entry: FeedEntry) -> Bool {
            entry.send?.locked ?? false
        }

        func statusText(for entry: FeedEntry) -> String {
            let action: String

            switch entry.kind {
            case .item:
                action = "new to their atmosphere"
            case .reply:
                action = "replied to your \(entry.item?.item.title.lowercased() ?? "moon")"
            case .send:
                action = "sent you a capsule"
            }

            return "\(action) · \(agoText(for: entry.timestamp))"
        }

        func itemTitle(for entry: FeedEntry) -> String {
            guard let item = catalogItem(for: entry), !isLocked(entry) else { return "LOCKED" }
            guard let subtitle = item.subtitle else { return item.title.uppercased() }
            return "\(item.title.uppercased()) by \(subtitle.uppercased())"
        }

        func captionText(for entry: FeedEntry) -> String? {
            if let reply = entry.reply {
                return "\"\(reply.text)\""
            }
            return catalogItem(for: entry)?.kind.activity
        }

        func prompt(for entry: FeedEntry) -> String {
            let name = person(for: entry)?.name.firstName ?? ""
            return sentIds.contains(entry.id) ? "sent to \(name)" : "send to \(name)"
        }

        func canReply(to entry: FeedEntry) -> Bool {
            entry.item != nil
        }

        private func agoText(for date: Date) -> String {
            let minutes = max(Int(Date.now.timeIntervalSince(date) / 60), 0)

            switch minutes {
            case ..<60:
                return "\(max(minutes, 1))m ago"
            case ..<1440:
                return "\(minutes / 60)h ago"
            default:
                return "\(minutes / 1440)d ago"
            }
        }

    }

}
