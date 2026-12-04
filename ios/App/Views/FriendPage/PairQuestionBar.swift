//
//  PairQuestionBar.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct PairQuestionBar: View {

    // MARK: - Properties

    let text: String
    let action: () -> Void

    // MARK: - UI

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)
                .multilineTextAlignment(.center)
                .padding(Constants.Padding.section - Constants.Padding.planetLabel)
                .frame(maxWidth: .infinity)
                .glassCard()
        }
        .buttonStyle(.plain)
    }

}
