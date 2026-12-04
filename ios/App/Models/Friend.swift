//
//  Friend.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

struct Friend: Codable, Hashable, Identifiable {

    let avatarUrl: String?
    let city: String?
    let hasNew: Bool
    let hereNow: Bool
    let id: Int
    let mood: Mood?
    let name: String
    let signalDays: Int?
    let timezone: String?
    let username: String

}
