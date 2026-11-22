//
//  FriendRequest.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

struct FriendRequest: Codable, Hashable, Identifiable {

    let id: Int
    let sender: UserSummary

}
