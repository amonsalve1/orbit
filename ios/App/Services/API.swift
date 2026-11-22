//
//  API.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

enum API {

    static let service: APIService = Config.usesMock || Config.isPreview ? MockAPIService() : LiveAPIService()

}
