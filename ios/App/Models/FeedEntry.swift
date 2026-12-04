//
//  FeedEntry.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation

struct FeedEntry: Codable, Hashable, Identifiable {

    let item: ShelfItem?
    let kind: Kind
    let reply: Reply?
    let send: Send?
    let timestamp: Date
    let user: UserSummary?

    var id: String {
        "\(kind.rawValue)-\(reply?.id ?? send?.id ?? item?.id ?? 0)"
    }

    enum Kind: String, Codable, Hashable {

        case item
        case reply
        case send

    }

}
