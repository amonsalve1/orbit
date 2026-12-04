//
//  CatalogItem.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

struct CatalogItem: Codable, Hashable, Identifiable {

    let id: Int
    let imageUrl: String?
    let kind: CatalogKind
    let subtitle: String?
    let title: String

}
