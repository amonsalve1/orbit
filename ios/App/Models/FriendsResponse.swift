//
//  FriendsResponse.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/22/26.
//

import Foundation

struct FriendsResponse: Codable, Hashable {

    let friends: [Friend]
    let requests: [FriendRequest]

}
