//
//  Ring.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/29/26.
//

import Foundation

enum Ring: CaseIterable {

    case inner
    case middle
    case outer

    init(signalDays: Int?) {
        switch signalDays {
        case .some(0...3):
            self = .inner
        case .some(4...9):
            self = .middle
        default:
            self = .outer
        }
    }

}
