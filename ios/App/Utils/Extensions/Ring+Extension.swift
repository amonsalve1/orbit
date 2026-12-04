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
        switch self {
        case .inner:
            Constants.Sizes.planetInner
        case .middle:
            Constants.Sizes.planetMiddle
        case .outer:
            Constants.Sizes.planetOuter
        }
    }

    var initialsFont: Font {
        switch self {
        case .inner:
            Constants.Fonts.caption
        case .middle:
            Constants.Fonts.body
        case .outer:
            Constants.Fonts.headline
        }
    }

    var liveDotSize: CGFloat {
        switch self {
        case .inner:
            Constants.Sizes.liveDotInner
        case .middle:
            Constants.Sizes.liveDotMiddle
        case .outer:
            Constants.Sizes.liveDotOuter
        }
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

}
