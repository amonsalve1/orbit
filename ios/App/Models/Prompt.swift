//
//  Prompt.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation

struct Prompt: Codable, Hashable, Identifiable {

    let answers: [Answer]
    let groupId: Int
    let id: Int
    let text: String
    let weekStart: String

}
