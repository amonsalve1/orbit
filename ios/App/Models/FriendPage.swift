//
//  FriendPage.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

struct FriendPage: Codable, Hashable, Identifiable {

    let avatarUrl: String?
    let city: String?
    let hereNow: Bool
    let id: Int
    let mood: Mood?
    let moons: [Moon]
    let name: String
    let overlap: Overlap?
    let question: Question?
    let sends: [Send]
    let shelf: [ShelfItem]
    let signalDays: Int?
    let timezone: String?

}
