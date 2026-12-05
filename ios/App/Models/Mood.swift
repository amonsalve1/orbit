//
//  Mood.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

enum Mood: String, CaseIterable, Codable, Hashable {

    case happy
    case proud
    case grateful
    case loved
    case excited
    case hyped
    case inspired
    case lockedIn = "locked in"
    case okay
    case calm
    case cozy
    case nostalgic
    case tired
    case swamped
    case stressed
    case burntOut = "burnt out"
    case sad
    case lonely
    case homesick
    case anxious

    static let fallback = Mood.okay

    private static let legacy: [String: Mood] = [
        "good": .happy,
        "quiet": .calm,
        "rough": .stressed
    ]

    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = Mood(rawValue: raw) ?? Mood.legacy[raw] ?? Mood.fallback
    }

}
