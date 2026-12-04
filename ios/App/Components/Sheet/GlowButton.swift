//
//  GlowButton.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct GlowButton: View {

    // MARK: - Properties

    let title: String
    var isEnabled = true
    var isFilled = false
    let action: () -> Void

    // MARK: - UI

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Constants.Fonts.body)
                .fontWeight(isFilled ? .bold : .regular)
                .foregroundStyle(isFilled ? Constants.Colors.textOnHighlight : Constants.Colors.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Constants.Padding.stackSpacing)
                .background(isFilled ? Constants.Colors.highlight : Constants.Colors.field, in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(Constants.Colors.fieldStroke)
                }
                .shadow(color: Constants.Colors.highlight.opacity(isEnabled ? 0.42 : 0), radius: 13.5)
        }
        .buttonStyle(PressButtonStyle())
        .opacity(isEnabled ? 1 : 0.5)
        .disabled(!isEnabled)
    }

}
