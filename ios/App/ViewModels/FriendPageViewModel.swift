//
//  FriendPageViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation
import Observation

extension FriendPageView {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var page: FriendPage?
        var errorMessage: String?
        var sheet: Sheet?

        private let friendId: Int
        private let api: APIService

        // MARK: - Init

        init(friendId: Int, api: APIService = API.service) {
            self.friendId = friendId
            self.api = api
        }

        // MARK: - Computed Properties

        var firstName: String {
            page?.name.split(separator: " ").first.map(String.init) ?? ""
        }

        var detailText: String {
            [page?.mood?.rawValue, localTime, page?.city]
                .compactMap { $0 }
                .joined(separator: " · ")
        }

        var signalText: String {
            page?.signalDays.signalText ?? ""
        }

        var overlapText: String? {
            guard let overlap = page?.overlap else { return nil }
            return "both home \(overlap.start.shortDate) to \(overlap.end.shortDate)"
        }

        var sentToYou: [Send] {
            guard let page else { return [] }
            return page.sends.filter { $0.sender.id == page.id }
        }

        var moons: [Moon] {
            page?.moons.sorted { $0.timestamp > $1.timestamp } ?? []
        }

        private var localTime: String? {
            guard let identifier = page?.timezone, let timeZone = TimeZone(identifier: identifier) else {
                return nil
            }

            var style = Date.FormatStyle(date: .omitted, time: .shortened)
            style.timeZone = timeZone
            return Date.now.formatted(style).lowercased()
        }

        // MARK: - Requests

        func fetchPage() async {
            if page == nil {
                errorMessage = nil
            }

            do {
                page = try await api.fetchFriendPage(userId: friendId)
            } catch where !error.isCancellation {
                errorMessage = error.localizedDescription
            } catch {}
        }

        // MARK: - Helpers

        func dateText(for moon: Moon) -> String {
            DateFormatter.shortDate.string(from: moon.timestamp).lowercased()
        }

    }

    enum Sheet: Identifiable {

        case answer(Question)
        case checkIn
        case plan(Overlap)
        case reply(ShelfItem)
        case send
        case verdict(Send)

        var id: String {
            switch self {
            case .answer(let question):
                "answer-\(question.id)"
            case .checkIn:
                "checkIn"
            case .plan:
                "plan"
            case .reply(let shelfItem):
                "reply-\(shelfItem.id)"
            case .send:
                "send"
            case .verdict(let send):
                "verdict-\(send.id)"
            }
        }

    }

}
