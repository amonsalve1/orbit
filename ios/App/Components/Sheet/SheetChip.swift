//
//  SheetChip.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SheetChip: View {

    // MARK: - Properties

    let title: String
    let isSelected: Bool
    let action: () -> Void

    // MARK: - UI

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Constants.Fonts.body)
                .fontWeight(isSelected ? .bold : .regular)
                .foregroundStyle(isSelected ? Constants.Colors.textOnHighlight : Constants.Colors.textSecondary)
                .padding(.horizontal, Constants.Padding.pillHorizontal)
                .padding(.vertical, Constants.Padding.planetLabel)
                .background(isSelected ? Constants.Colors.textSecondary : .clear, in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(Constants.Colors.fieldStroke)
                }
                .motion(Constants.Motion.select, value: isSelected)
        }
        .buttonStyle(PressButtonStyle())
        .sensoryFeedback(.selection, trigger: isSelected) { _, isNowSelected in
            isNowSelected
        }
    }

}
