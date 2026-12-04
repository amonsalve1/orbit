//
//  ReadoutLink.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct ReadoutLink: View {

    // MARK: - Properties

    let title: String
    let value: String
    let actionTitle: String
    let alignment: HorizontalAlignment
    let action: () -> Void

    // MARK: - UI

    var body: some View {
        VStack(alignment: alignment, spacing: Constants.Padding.planetLabel * 2) {
            Text(title.uppercased())
                .font(Constants.Fonts.tabLabel)
                .foregroundStyle(Constants.Colors.textPrimary)

            HStack(spacing: Constants.Padding.stackSpacing) {
                Text(value)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)

                actionButton
            }
        }
    }

    private var actionButton: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Constants.Stroke.hairline * 4) {
                HStack(spacing: Constants.Padding.planetLabel) {
                    Text(actionTitle)
                        .font(Constants.Fonts.body)

                    Image("readout-arrow")
                        .resizable()
                        .frame(width: Constants.Sizes.readoutArrow, height: Constants.Sizes.readoutArrow * 0.8)
                        .rotationEffect(.degrees(90))
                }

                Rectangle()
                    .frame(height: Constants.Stroke.card)
            }
            .foregroundStyle(Constants.Colors.accent)
            .fixedSize()
        }
        .buttonStyle(.plain)
    }

}
