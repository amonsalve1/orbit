//
//  IncomingButton.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct IncomingButton: View {

    // MARK: - Properties

    let count: Int
    let action: () -> Void

    // MARK: - Constants

    private let title = "INCOMING"

    // MARK: - UI

    var body: some View {
        Button(action: action) {
            VStack(spacing: Constants.Padding.cardSpacing) {
                dish
                label
            }
        }
        .buttonStyle(.plain)
    }

    private var dish: some View {
        Image(systemName: "antenna.radiowaves.left.and.right")
            .font(Constants.Fonts.title)
            .foregroundStyle(Constants.Colors.accent)
            .frame(width: Constants.Sizes.incoming, height: Constants.Sizes.incoming)
            .background(Constants.Colors.accent.opacity(0.12), in: Circle())
            .overlay {
                Circle()
                    .stroke(Constants.Colors.accent, lineWidth: Constants.Stroke.card)
            }
            .shadow(color: Constants.Colors.accent.opacity(0.4), radius: 8)
            .overlay(alignment: .topTrailing) {
                badge
            }
    }

    private var badge: some View {
        Text("\(count)")
            .font(Constants.Fonts.caption)
            .foregroundStyle(Constants.Colors.textOnHighlight)
            .frame(width: Constants.Sizes.badge, height: Constants.Sizes.badge)
            .background(Constants.Colors.accent, in: Circle())
    }

    private var label: some View {
        Text(title)
            .font(Constants.Fonts.caption)
            .foregroundStyle(Constants.Colors.accent)
    }

}

#Preview {
    IncomingButton(count: 2) {}
        .padding()
        .background(Constants.Colors.background)
}
