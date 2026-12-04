//
//  HereNowBubble.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct HereNowBubble: View {

    // MARK: - Properties

    let friend: Friend

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.cardSpacing) {
            GlassPlanet(
                text: friend.name.initials,
                glow: friend.moodColor,
                size: Constants.Sizes.hereNow,
                photo: friend.avatarUrl
            )

            HStack(spacing: Constants.Padding.planetLabel) {
                LiveDot()

                Text(friend.name.split(separator: " ").first.map(String.init) ?? friend.name)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)
            }
        }
    }

}
