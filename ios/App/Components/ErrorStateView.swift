//
//  ErrorStateView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

struct ErrorStateView: View {

    // MARK: - Properties

    @State private var retryCount = 0

    let message: String
    let retry: () -> Void

    // MARK: - Constants

    private let symbol = "antenna.radiowaves.left.and.right.slash"
    private let retryTitle = "try again"

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.stackSpacing) {
            icon
                .entrance()

            messageText
                .entrance(step: 1)

            retryButton
                .entrance(step: 2)
        }
        .sensoryFeedback(.error, trigger: message)
        .padding(.horizontal, Constants.Padding.screenHorizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Constants.Colors.background)
    }

    private var icon: some View {
        Image(systemName: symbol)
            .font(Constants.Fonts.stateIcon)
            .foregroundStyle(Constants.Colors.fading)
            .symbolEffect(.bounce, value: retryCount)
    }

    private var messageText: some View {
        Text(message)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .multilineTextAlignment(.center)
    }

    private var retryButton: some View {
        Button(retryTitle) {
            retryCount += 1
            retry()
        }
        .buttonStyle(CapsuleButtonStyle())
    }

}

#Preview {
    ErrorStateView(message: "Could not reach the server") {}
}
