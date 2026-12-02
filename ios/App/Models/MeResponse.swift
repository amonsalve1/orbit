//
//  MeResponse.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import Foundation

struct MeResponse: Codable, Hashable {

    let sends: [Send]
    let shelf: [ShelfItem]
    let user: User

}
