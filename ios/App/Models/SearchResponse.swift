//
//  SearchResponse.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import Foundation

struct SearchResponse: Codable, Hashable {

    let results: [CatalogItem]

}
