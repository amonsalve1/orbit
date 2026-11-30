//
//  Question.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

struct Question: Codable, Hashable, Identifiable {

    let id: Int
    let mine: String?
    let text: String
    let theirs: String?

}
