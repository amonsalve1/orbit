//
//  RequestRow.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import SwiftUI

struct RequestRow: View {

    // MARK: - Properties

    let request: FriendRequest
    let onAnswer: (Bool) -> Void

    // MARK: - Constants

    private let acceptTitle = "accept"
    private let declineSymbol = "xmark"

    // MARK: - UI

    var body: some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            GlassPlanet(
                text: request.sender.name.initials,
                glow: Constants.Colors.accent,
                size: Constants.Sizes.requestPlanet,
                photo: request.sender.avatarUrl
            )

            nameStack

            Spacer()

            acceptButton
            declineButton
        }
        .padding(.horizontal, Constants.Padding.section)
        .padding(.vertical, Constants.Padding.stackSpacing)
        .glassCard()
    }

    private var nameStack: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
            Text(request.sender.name)
                .font(Constants.Fonts.headline)
                .foregroundStyle(Constants.Colors.textPrimary)

            Text("@\(request.sender.username)")
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
        }
    }

    private var acceptButton: some View {
        Button(acceptTitle) {
            onAnswer(true)
        }
        .buttonStyle(CapsuleButtonStyle(isFilled: true))
    }

    private var declineButton: some View {
        Button {
            onAnswer(false)
        } label: {
            Image(systemName: declineSymbol)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textPrimary)
                .frame(width: Constants.Sizes.circleButton, height: Constants.Sizes.circleButton)
                .overlay {
                    Circle()
                        .stroke(Constants.Colors.fieldStroke)
                }
        }
        .buttonStyle(.plain)
    }

}

#Preview {
    List {
        RequestRow(
            request: FriendRequest(id: 41, sender: UserSummary(avatarUrl: nil, id: 10, name: "zach lam", username: "zach"))
        ) { _ in }
    }
}
