//
//  EmptyStateView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

struct EmptyStateView: View {

    // MARK: - Properties

    let symbol: String
    let message: String

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.stackSpacing) {
            icon
                .entrance()

            messageText
                .entrance(step: 1)
        }
        .padding(.horizontal, Constants.Padding.screenHorizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Constants.Colors.background)
    }

    private var icon: some View {
        Image(systemName: symbol)
            .font(Constants.Fonts.stateIcon)
            .foregroundStyle(Constants.Colors.textSecondary)
            .symbolEffect(.pulse)
    }

    private var messageText: some View {
        Text(message)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textSecondary)
            .multilineTextAlignment(.center)
    }

}

#Preview {
    EmptyStateView(symbol: "person.2", message: "no friends in orbit yet")
}
