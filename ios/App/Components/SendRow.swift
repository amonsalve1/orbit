//
//  SendRow.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import SwiftUI

struct SendRow: View {

    // MARK: - Properties

    let send: Send
    let onTried: () -> Void

    // MARK: - Constants

    private let triedTitle = "tried it"
    private let lockedMessage = "note unlocks when you try it"

    // MARK: - UI

    var body: some View {
        HStack(alignment: .top, spacing: Constants.Padding.stackSpacing) {
            Image(systemName: send.item.kind.symbol)
                .foregroundStyle(Constants.Colors.textSecondary)
                .frame(width: Constants.Sizes.kindIcon)

            details

            Spacer()

            if send.locked {
                triedButton
            }
        }
        .padding(Constants.Padding.card)
        .background(Constants.Colors.secondaryBackground, in: RoundedRectangle(cornerRadius: Constants.Radius.card))
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
            Text(send.item.title)
                .font(Constants.Fonts.headline)
                .foregroundStyle(Constants.Colors.textPrimary)

            Text(send.locked ? lockedMessage : send.note ?? "")
                .font(Constants.Fonts.body)
                .foregroundStyle(send.locked ? Constants.Colors.textSecondary : Constants.Colors.textPrimary)

            if let verdict = send.verdict {
                Text(verdict)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.accent)
            }
        }
    }

    private var triedButton: some View {
        Button(triedTitle, action: onTried)
            .font(Constants.Fonts.caption)
            .tint(Constants.Colors.accent)
            .buttonStyle(.bordered)
    }

}
