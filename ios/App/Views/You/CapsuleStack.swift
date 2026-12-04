//
//  CapsuleStack.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct CapsuleStack: View {

    // MARK: - Properties

    let send: Send
    let action: () -> Void

    // MARK: - Constants

    private let openTitle = "tried it · open"
    private let backScale: CGFloat = 0.94
    private let backDrop: CGFloat = 17

    // MARK: - UI

    var body: some View {
        ZStack(alignment: .top) {
            capsule(isFront: false)
                .scaleEffect(backScale)
                .offset(y: backDrop)

            capsule(isFront: true)
        }
        .padding(.bottom, backDrop)
    }

    // MARK: - Supporting

    private func capsule(isFront: Bool) -> some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
                HStack(spacing: Constants.Padding.cardSpacing + 2) {
                    GlassPlanet(
                        text: send.sender.name.initials,
                        glow: .clear,
                        size: Constants.Sizes.capsuleAvatar,
                        photo: send.sender.avatarUrl
                    )

                    Text("\(send.sender.username) sent you a capsule")
                        .font(Constants.Fonts.capsuleCaption)
                        .lineLimit(1)
                        .fixedSize()
                }

                Text(send.item.title)
                    .font(Constants.Fonts.headline)
                    .lineLimit(1)
            }
            .foregroundStyle(Constants.Colors.textPrimary)

            Spacer(minLength: 0)

            Button(openTitle, action: action)
                .font(Constants.Fonts.capsuleCaption)
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(Constants.Colors.textOnHighlight)
                .padding(Constants.Padding.cardSpacing + 1)
                .background(isFront ? Constants.Colors.highlight : Constants.Colors.textSecondary, in: Capsule())
                .disabled(!isFront)
        }
        .padding(.horizontal, Constants.Padding.capsuleHorizontal - Constants.Padding.stackSpacing)
        .padding(.vertical, Constants.Padding.stackSpacing)
        .background(Constants.Colors.capsule, in: Capsule())
        .overlay {
            Capsule()
                .stroke(
                    isFront ? Constants.Colors.highlight : Constants.Colors.fieldStroke,
                    lineWidth: Constants.Stroke.card
                )
        }
    }

}
