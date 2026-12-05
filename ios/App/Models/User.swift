//
//  User.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

struct User: Codable, Hashable, Identifiable {

    let avatarUrl: String?
    let city: String?
    let college: String?
    let id: Int
    let mood: Mood?
    let name: String
    let timezone: String?
    let username: String

}
