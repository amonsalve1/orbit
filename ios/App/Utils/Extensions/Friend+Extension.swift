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
        signalDays.signalText
    }

}
