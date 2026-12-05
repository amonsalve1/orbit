//
//  Answer.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation

struct Answer: Codable, Hashable, Identifiable {

    let audioUrl: String?
    let id: Int
    let photoUrl: String?
    let promptId: Int
    let timestamp: Date
    let user: UserSummary

}
