//
//  PlanetView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/29/26.
//

import SwiftUI

struct PlanetView: View {

    // MARK: - Properties

    let friend: Friend

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.planetLabel) {
            planet
            nameText
        }
        .opacity(friend.ring == .outer ? Constants.Opacity.outerRing : 1)
    }

    private var planet: some View {
        Circle()
            .fill(friend.moodColor)
            .frame(width: Constants.Sizes.planet, height: Constants.Sizes.planet)
            .overlay(alignment: .topTrailing) {
                newDot
            }
    }

    @ViewBuilder
    private var newDot: some View {
        if friend.hasNew {
            Circle()
                .fill(Constants.Colors.accent)
                .frame(width: Constants.Sizes.newDot, height: Constants.Sizes.newDot)
        }
    }

    private var nameText: some View {
        Text(friend.name)
            .font(Constants.Fonts.caption)
            .foregroundStyle(Constants.Colors.textPrimary)
            .lineLimit(1)
            .fixedSize()
    }

}

#Preview {
    PlanetView(
        friend: Friend(
            city: "new york",
            hasNew: true,
            hereNow: false,
            id: 2,
            mood: .rough,
            name: "dani okafor",
            signalDays: 2,
            timezone: "America/New_York",
            username: "dani"
        )
    )
}
