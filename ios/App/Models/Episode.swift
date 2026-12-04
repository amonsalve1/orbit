//
//  Episode.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation

struct Episode: Codable, Hashable, Identifiable {

    let audioUrl: String?
    let clips: [Clip]
    let promptId: Int
    let text: String
    let weekStart: String

    var id: Int {
        promptId
    }

}
