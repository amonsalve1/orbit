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
        var isFlipped = false

        let friend: Friend?

        private let friendId: Int
        private let api: APIService

        // MARK: - Init

        init(friendId: Int, api: APIService = API.service) {
            self.friendId = friendId
            self.friend = nil
            self.api = api
        }

        init(friend: Friend, api: APIService = API.service) {
            self.friendId = friend.id
            self.friend = friend
            self.api = api
        }

        // MARK: - Computed Properties

        var receiverId: Int {
            page?.id ?? friendId
        }

        var avatarUrl: String? {
            page?.avatarUrl ?? friend?.avatarUrl
        }

        var name: String? {
            friend?.name ?? page?.name
        }

        var firstName: String {
            name?.firstName ?? ""
        }

        var mood: Mood? {
            page.map(\.mood) ?? friend?.mood
        }

        var heroMood: Mood {
            friend?.mood ?? page?.mood ?? Mood.fallback
        }

        var hereNow: Bool {
            page?.hereNow ?? friend?.hereNow ?? false
        }

        var flipLabel: String {
            "flip between \(firstName)'s planet and photo"
        }

        var signalText: String {
            (page.map(\.signalDays) ?? friend?.signalDays).signalText
        }

        var overlapText: String? {
            guard let overlap = page?.overlap else { return nil }
            return "\(overlap.start.shortDate) - \(overlap.end.shortDate)"
        }

        var launchTitle: String? {
            guard let start = page?.overlap?.start, let date = DateFormatter.apiDate.date(from: start) else {
                return nil
            }
            let days = Calendar.current.dateComponents([.day], from: .now, to: date).day ?? 0
            return "launch window · d-\(max(days, 0))"
        }

        var moodText: String? {
            mood.map { "feeling \($0.rawValue)" }
        }

        var placeText: String {
            [localTime, page.map(\.city) ?? friend?.city]
                .compactMap { $0 }
                .joined(separator: " ")
        }

        var sendText: String {
            guard let page else { return "" }
            let inTransit = page.sends.filter { $0.receiver.id == page.id && $0.verdict == nil }.count
            return inTransit == 0 ? "none in transit" : "\(inTransit) in transit"
        }

        var sentToYou: [Send] {
            guard let page else { return [] }
            return page.sends.filter { $0.sender.id == page.id }
        }

        var arcItems: [ShelfItem] {
            guard let shelf = page?.shelf else { return [] }
            return shelf.filter { $0.youBoth == true } + shelf.filter { $0.youBoth != true }
        }

        var questionText: String {
            guard let question = page?.question else { return "" }
            if question.mine == nil {
                return "pair question · answer to hear \(firstName)'s response"
            }
            return question.theirs.map { "\(firstName): \($0)" } ?? "waiting for \(firstName)"
        }

        var moons: [Moon] {
            page?.moons.sorted { $0.timestamp > $1.timestamp } ?? []
        }

        private var localTime: String? {
            guard let identifier = page.map(\.timezone) ?? friend?.timezone, let timeZone = TimeZone(identifier: identifier) else {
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

    struct Flight: Equatable {

        let friend: Friend
        let origin: CGPoint?
        let isZoomed: Bool
        let isLanded: Bool
        let isPageVisible: Bool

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
