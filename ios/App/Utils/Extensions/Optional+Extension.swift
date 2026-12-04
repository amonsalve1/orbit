//
//  Optional+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

extension Optional where Wrapped == Int {

    var signalText: String {
        guard let days = self else { return "no signal yet" }

        switch days {
        case 0:
            return "today"
        case 1:
            return "1 day ago"
        case 2..<10:
            return "\(days) days ago"
        default:
            return "\(days) days"
        }
    }

}
