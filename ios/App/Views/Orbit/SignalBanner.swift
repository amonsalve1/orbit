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

            Image("tab-signals")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Constants.Colors.fading)
                .frame(height: Constants.Sizes.tabIcon)
                .frame(width: Constants.Sizes.bannerIcon, height: Constants.Sizes.bannerIcon)
                .overlay {
                    Circle()
                        .stroke(Constants.Colors.fading)
                }
        }
        .padding(.leading, Constants.Padding.section - Constants.Padding.planetLabel)
        .padding(.trailing, Constants.Padding.stackSpacing)
        .padding(.vertical, Constants.Padding.pillVertical + Constants.Padding.planetLabel)
        .background(
            LinearGradient(
                colors: [Constants.Colors.fading.opacity(0.18), Constants.Colors.textOnHighlight.opacity(0.13)],
                startPoint: .leading,
                endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: Constants.Radius.banner)
        )
        .overlay {
            RoundedRectangle(cornerRadius: Constants.Radius.banner)
                .stroke(Constants.Colors.fading, lineWidth: Constants.Stroke.hairline)
        }
    }

}
