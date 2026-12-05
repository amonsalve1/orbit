//
//  Config.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

enum Config {

    static let baseURL = ProcessInfo.processInfo.environment["ORBIT_BASE_URL"] ?? "https://104-196-152-120.sslip.io"
    static let usesMock = false

    static var isPreview: Bool {
        ProcessInfo.processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }

}
