//
//  UserSummary.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

struct UserSummary: Codable, Hashable, Identifiable {

    let avatarUrl: String?
    let id: Int
    let name: String
    let username: String

}
