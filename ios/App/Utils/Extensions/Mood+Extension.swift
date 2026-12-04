//
//  Mood+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import SwiftUI

extension Mood {

    var title: String {
        rawValue
    }

    var family: MoodFamily {
        switch self {
        case .happy, .proud, .grateful, .loved:
            .bright
        case .excited, .hyped, .inspired, .lockedIn:
            .buzzing
        case .okay, .calm, .cozy, .nostalgic:
            .steady
        case .tired, .swamped, .stressed, .burntOut:
            .stretched
        case .sad, .lonely, .homesick, .anxious:
            .heavy
        }
    }

    var color: Color {
        Color(hex: hex)
    }

    private var hex: UInt32 {
        switch self {
        case .happy:
            0x8F9BFF
        case .proud:
            0x7C86F0
        case .grateful:
            0xA9B2FF
        case .loved:
            0x8E86F2
        case .excited:
            0x4FA9F2
        case .hyped:
            0x3E9BE8
        case .inspired:
            0x82CBF3
        case .lockedIn:
            0x5A9FD6
        case .okay:
            0xA3A9F2
        case .calm:
            0xBCC2F6
        case .cozy:
            0xC4BBEE
        case .nostalgic:
            0xB2ADD9
        case .tired:
            0x8670B8
        case .swamped:
            0x7A55C8
        case .stressed:
            0x8B5FD8
        case .burntOut:
            0x64479E
        case .sad:
            0x9A5E93
        case .lonely:
            0xB5689E
        case .homesick:
            0xC47CA6
        case .anxious:
            0xA86FB8
        }
    }

}
