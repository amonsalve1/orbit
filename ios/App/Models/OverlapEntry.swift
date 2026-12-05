//
//  OverlapEntry.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/1/26.
//

import Foundation

struct OverlapEntry: Codable, Hashable, Identifiable {

    let days: Int
    let end: String
    let friend: UserSummary
    let start: String

    var id: Int {
        friend.id
    }

    enum CodingKeys: String, CodingKey {
        case days
        case end = "endDate"
        case friend
        case start = "startDate"
    }

}
