//
//  FriendRow.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import SwiftUI

struct FriendRow: View {

    // MARK: - Properties

    let friend: Friend
    let onCheckIn: () -> Void

    // MARK: - Constants

    private let checkInTitle = "log"

    // MARK: - UI

    var body: some View {
        HStack(spacing: Constants.Padding.screenHorizontal) {
            GlassPlanet(
                text: friend.name.initials,
                glow: friend.moodColor,
                size: Constants.Sizes.friendPlanet,
                photo: friend.avatarUrl
            )

            nameStack

            Spacer()

            checkInButton
        }
    }

    private var nameStack: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
            Text(friend.name)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)

            Text(detailText)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
        }
    }

    private var checkInButton: some View {
        Button(checkInTitle, action: onCheckIn)
            .buttonStyle(CapsuleButtonStyle())
    }

    // MARK: - Supporting

    private var detailText: String {
        [friend.mood?.rawValue, friend.signalText]
            .compactMap { $0 }
            .joined(separator: " · ")
    }

}

#Preview {
    List {
        FriendRow(
            friend: Friend(
                avatarUrl: nil,
                city: "new york",
                hasNew: true,
                hereNow: false,
                id: 2,
                mood: .stressed,
                name: "dani okafor",
                signalDays: 2,
                timezone: "America/New_York",
                username: "dani"
            )
        ) {}
    }
}
