//
//  ShelfItem.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

struct ShelfItem: Codable, Hashable, Identifiable {

    let id: Int
    let item: CatalogItem
    let shelf: String
    let timestamp: Date
    let youBoth: Bool?

}
