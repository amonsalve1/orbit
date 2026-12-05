//
//  CheckInMethod+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import Foundation

extension CheckInMethod {

    var title: String {
        switch self {
        case .call:
            "CALL"
        case .facetime:
            "VIDEO CALL"
        case .inPerson:
            "IN-PERSON VISIT"
        case .other:
            "OTHER"
        case .text:
            "TEXT"
        case .visit:
            "VISIT"
        }
    }

}
