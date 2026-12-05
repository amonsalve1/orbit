//
//  FeedResponse.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation

struct FeedResponse: Codable, Hashable {

    let feed: [FeedEntry]
    let lastFeedAt: Date?

}
