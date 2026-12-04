//
//  SignalBanner.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SignalBanner: View {

    // MARK: - Properties

    let friend: Friend

    // MARK: - Constants

    private let title = "SIGNAL FADING"

    // MARK: - UI

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
                Text(title)
                    .font(Constants.Fonts.headline)
                    .foregroundStyle(Constants.Colors.fading)

                Text("\(friend.name) · \(friend.signalDays ?? 0) days since last contact")
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textPrimary)
            }

            Spacer()

            Image(systemName: "dot.radiowaves.left.and.right")
                .font(Constants.Fonts.headline)
                .foregroundStyle(Constants.Colors.fading)
                .frame(width: Constants.Sizes.bannerIcon, height: Constants.Sizes.bannerIcon)
                .overlay {
                    Circle()
                        .stroke(Constants.Colors.fading)
                }
        }
        .padding(Constants.Padding.card)
        .background(Constants.Colors.fading.opacity(0.08), in: RoundedRectangle(cornerRadius: Constants.Radius.field))
        .overlay {
            RoundedRectangle(cornerRadius: Constants.Radius.field)
                .stroke(Constants.Colors.fading.opacity(0.7), lineWidth: Constants.Stroke.card)
        }
    }

}
