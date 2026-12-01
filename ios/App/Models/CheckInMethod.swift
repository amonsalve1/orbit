//
//  CheckInMethod.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

enum CheckInMethod: String, CaseIterable, Codable, Hashable, Identifiable {

    case call
    case facetime
    case inPerson = "in person"
    case other
    case text
    case visit

    var id: String {
        rawValue
    }

}
