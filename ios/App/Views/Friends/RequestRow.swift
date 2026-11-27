//
//  RequestRow.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import SwiftUI

struct RequestRow: View {

    // MARK: - Properties

    let request: FriendRequest
    let onAnswer: (Bool) -> Void

    // MARK: - Constants

    private let acceptTitle = "accept"
    private let declineSymbol = "xmark"

    // MARK: - UI

    var body: some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            nameText

            Spacer()

            acceptButton
            declineButton
        }
        .buttonStyle(.borderless)
    }

    private var nameText: some View {
        Text(request.sender.name)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
    }

    private var acceptButton: some View {
        Button(acceptTitle) {
            onAnswer(true)
        }
        .font(Constants.Fonts.headline)
        .tint(Constants.Colors.accent)
    }

    private var declineButton: some View {
        Button {
            onAnswer(false)
        } label: {
            Image(systemName: declineSymbol)
        }
        .tint(Constants.Colors.textSecondary)
    }

}

#Preview {
    List {
        RequestRow(
            request: FriendRequest(id: 41, sender: UserSummary(id: 10, name: "zach lam", username: "zach"))
        ) { _ in }
    }
}
