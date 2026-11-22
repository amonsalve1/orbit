//
//  JSONDecoder+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

extension JSONDecoder {

    static var orbit: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .secondsSince1970
        return decoder
    }

}
