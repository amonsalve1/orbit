//
//  GroupChip.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct GroupChip: View {

    // MARK: - Properties

    let title: String
    let isSelected: Bool
    var showsIcon = true
    let action: () -> Void

    // MARK: - UI

    var body: some View {
        Button(action: action) {
            HStack(spacing: Constants.Padding.planetLabel) {
                if showsIcon {
                    Image("tab-groups")
                        .resizable()
                        .frame(width: Constants.Sizes.chipIconWidth, height: Constants.Sizes.chipIconHeight)
                        .rotationEffect(.degrees(-9.24))
                }

                Text(title)
                    .font(Constants.Fonts.body)
            }
            .foregroundStyle(isSelected ? Constants.Colors.textOnHighlight : Constants.Colors.textPrimary)
            .padding(.horizontal, Constants.Padding.pillHorizontal)
            .padding(.vertical, Constants.Padding.planetLabel)
            .background(isSelected ? Constants.Colors.highlight : .clear, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(isSelected ? Constants.Colors.highlight : Constants.Colors.fieldStroke)
            }
        }
        .buttonStyle(.plain)
    }

}
