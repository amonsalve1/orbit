//
//  Friend+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import SwiftUI

extension Friend {

    var moodColor: Color {
        mood?.color ?? Constants.Colors.moodUnknown
    }

    var ring: Ring {
        Ring(signalDays: signalDays)
    }

    var signalText: String {
        guard let signalDays else { return "no signal yet" }

        switch signalDays {
        case 0:
            return "today"
        case 1:
            return "1 day ago"
        case 2..<10:
            return "\(signalDays) days ago"
        default:
            return "\(signalDays) days"
        }
    }

}
