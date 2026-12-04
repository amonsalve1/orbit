//
//  CapsuleButtonStyle.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct CapsuleButtonStyle: ButtonStyle {

    // MARK: - Properties

    let isFilled: Bool

    // MARK: - Init

    init(isFilled: Bool = false) {
        self.isFilled = isFilled
    }

    // MARK: - UI

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Constants.Fonts.caption)
            .foregroundStyle(isFilled ? Constants.Colors.textOnHighlight : Constants.Colors.textPrimary)
            .padding(.horizontal, Constants.Padding.pillHorizontal)
            .padding(.vertical, Constants.Padding.pillVertical)
            .background(isFilled ? Constants.Colors.highlight : .clear, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(isFilled ? Constants.Colors.highlight : Constants.Colors.fieldStroke)
            }
            .shadow(color: isFilled ? Constants.Colors.highlight.opacity(0.4) : .clear, radius: 4)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }

}
