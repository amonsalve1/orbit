//
//  Error+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import Foundation

extension Error {

    var isCancellation: Bool {
        self is CancellationError || (self as? URLError)?.code == .cancelled
    }

}
