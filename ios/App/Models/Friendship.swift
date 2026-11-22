//
//  Friendship.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

struct Friendship: Codable, Hashable, Identifiable {

    let accepted: Bool?
    let id: Int
    let receiver: UserSummary
    let sender: UserSummary
    let timestamp: Date

}
