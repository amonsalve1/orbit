//
//  Ring+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import Foundation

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

}
