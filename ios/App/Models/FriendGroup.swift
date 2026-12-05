//
//  FriendGroup.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation

struct FriendGroup: Codable, Hashable, Identifiable {

    let id: Int
    let members: [UserSummary]
    let name: String
    let timezone: String?

}
