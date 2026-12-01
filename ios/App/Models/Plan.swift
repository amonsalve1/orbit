//
//  Plan.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/1/26.
//

import Foundation

struct Plan: Codable, Hashable, Identifiable {

    let creator: UserSummary
    let date: String?
    let friend: UserSummary
    let id: Int
    let title: String

}
