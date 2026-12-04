//
//  PromptCard.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct PromptCard: View {

    // MARK: - Properties

    let text: String
    let hasAnswered: Bool
    let action: (() -> Void)?

    // MARK: - Constants

    private let sendTitle = "send"
    private let recapTitle = "play recap"

    // MARK: - UI

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Sizes.promptGap) {
            Text(text)
                .font(Constants.Fonts.prompt)
                .tracking(-0.6)
                .foregroundStyle(Constants.Colors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let action {
                Button(action: action) {
                    Text(hasAnswered ? recapTitle : sendTitle)
                        .font(Constants.Fonts.body)
                        .fontWeight(hasAnswered ? .bold : .regular)
                        .foregroundStyle(hasAnswered ? Constants.Colors.textOnHighlight : Constants.Colors.textPrimary)
                        .frame(maxWidth: Constants.Sizes.promptButton)
                        .padding(.vertical, Constants.Padding.screenHorizontal)
                        .background(hasAnswered ? Constants.Colors.highlight : Constants.Colors.field, in: Capsule())
                        .overlay {
                            Capsule()
                                .stroke(Constants.Colors.fieldStroke)
                        }
                        .shadow(color: Constants.Colors.highlight.opacity(0.42), radius: 13.5)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, Constants.Padding.section - Constants.Padding.planetLabel)
        .padding(.top, Constants.Padding.section + Constants.Padding.cardSpacing + 2)
        .padding(.bottom, Constants.Padding.section + Constants.Padding.cardSpacing)
        .glassCard()
    }

}
