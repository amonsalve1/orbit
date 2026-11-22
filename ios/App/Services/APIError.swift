//
//  APIError.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

struct APIError: LocalizedError {

    // MARK: - Properties

    let statusCode: Int
    let message: String

    var errorDescription: String? {
        message
    }

    // MARK: - Init

    init(statusCode: Int, data: Data) {
        self.statusCode = statusCode
        let body = try? JSONDecoder().decode(ErrorBody.self, from: data)
        message = body?.error ?? HTTPURLResponse.localizedString(forStatusCode: statusCode)
    }

}

nonisolated private struct ErrorBody: Decodable {

    let error: String

}
