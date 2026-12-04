//
//  Send.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import Foundation

struct Send: Codable, Hashable, Identifiable {

    let id: Int
    let item: CatalogItem
    let locked: Bool
    let note: String?
    let receiver: UserSummary
    let sender: UserSummary
    let timestamp: Date
    let verdict: String?

}
