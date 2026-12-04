//
//  Clip.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation

struct Clip: Codable, Hashable {

    let audioUrl: String
    let photoUrl: String?
    let timestamp: Date
    let user: UserSummary

}
