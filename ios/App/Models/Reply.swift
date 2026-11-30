//
//  Reply.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

struct Reply: Codable, Hashable, Identifiable {

    let id: Int
    let itemId: Int
    let sender: UserSummary
    let text: String
    let timestamp: Date

}
