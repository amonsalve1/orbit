//
//  ErrorStateView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

struct ErrorStateView: View {

    // MARK: - Properties

    let message: String
    let retry: () -> Void

    // MARK: - Constants

    private let symbol = "exclamationmark.triangle"
    private let retryTitle = "try again"

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.stackSpacing) {
            icon
            messageText
            retryButton
        }
        .padding(.horizontal, Constants.Padding.screenHorizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Constants.Colors.background)
    }

    private var icon: some View {
        Image(systemName: symbol)
            .font(Constants.Fonts.stateIcon)
            .foregroundStyle(Constants.Colors.error)
    }

    private var messageText: some View {
        Text(message)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .multilineTextAlignment(.center)
    }

    private var retryButton: some View {
        Button(retryTitle, action: retry)
            .font(Constants.Fonts.headline)
            .tint(Constants.Colors.accent)
            .buttonStyle(.bordered)
    }

}

#Preview {
    ErrorStateView(message: "Could not reach the server") {}
}
