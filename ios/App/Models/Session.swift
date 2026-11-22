//
//  Session.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

struct Session: Codable, Hashable {

    let refreshToken: String
    let sessionExpiration: Date
    let sessionToken: String
    let user: User

}
