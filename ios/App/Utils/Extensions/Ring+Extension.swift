//
//  Ring+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

extension Ring {

    var label: String {
        switch self {
        case .inner:
            "≤3D"
        case .middle:
            "≤9D"
        case .outer:
            "10+"
        }
    }

    var radius: CGFloat {
        switch self {
        case .inner:
            Constants.Sizes.ringInner
        case .middle:
            Constants.Sizes.ringMiddle
        case .outer:
            Constants.Sizes.ringOuter
        }
    }

    var planetSize: CGFloat {
        Constants.Sizes.orbitPlanet
    }

    var glowSpread: CGFloat {
        switch self {
        case .inner:
            Constants.Sizes.glowSpreadInner
        case .middle:
            Constants.Sizes.glowSpreadMiddle
        case .outer:
            Constants.Sizes.glowSpreadOuter
        }
    }

    var jelly: CGFloat {
        switch self {
        case .inner:
            0
        case .middle:
            Constants.Motion.jellyMiddle
        case .outer:
            Constants.Motion.jellyOuter
        }
    }

    var jellyPeriod: Double {
        self == .outer ? Constants.Motion.jellyOuterPeriod : Constants.Motion.jellyMiddlePeriod
    }

    var drift: Double {
        self == .middle ? Constants.Motion.ringDriftReverse : Constants.Motion.ringDrift
    }

}
