//
//  Mood+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import SwiftUI

extension Mood {

    var color: Color {
        switch self {
        case .good:
            Constants.Colors.moodGood
        case .okay:
            Constants.Colors.moodOkay
        case .quiet:
            Constants.Colors.moodQuiet
        case .rough:
            Constants.Colors.moodRough
        }
    }

}
