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

    private let checkInTitle = "check in"

    // MARK: - UI

    var body: some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            moodDot
            nameStack

            Spacer()

            signalText
            checkInButton
        }
    }

    private var moodDot: some View {
        Circle()
            .fill(friend.moodColor)
            .frame(width: Constants.Sizes.moodDot, height: Constants.Sizes.moodDot)
    }

    private var nameStack: some View {
        VStack(alignment: .leading) {
            Text(friend.name)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)

            if let mood = friend.mood {
                Text(mood.rawValue)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }
        }
    }

    private var signalText: some View {
        Text(friend.signalText)
            .font(Constants.Fonts.caption)
            .foregroundStyle(Constants.Colors.textSecondary)
    }

    private var checkInButton: some View {
        Button(checkInTitle, action: onCheckIn)
            .font(Constants.Fonts.caption)
            .tint(Constants.Colors.accent)
            .buttonStyle(.borderless)
    }

}

#Preview {
    List {
        FriendRow(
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
        ) {}
    }
}
