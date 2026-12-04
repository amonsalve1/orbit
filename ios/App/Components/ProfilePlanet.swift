//
//  ProfilePlanet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct ProfilePlanet: View {

    // MARK: - Properties

    let name: String
    let mood: Mood?
    var photo: String?

    // MARK: - UI

    var body: some View {
        ZStack {
            GlassPlanet(
                text: name.initials,
                glow: mood?.color ?? Mood.fallback.color,
                size: Constants.Sizes.friendPhoto,
                photo: photo
            )

            Image("friend-ring")
                .resizable()
                .frame(width: Constants.Sizes.friendRing, height: Constants.Sizes.friendRing)
                .rotationEffect(.degrees(-27.94))
        }
    }

}
