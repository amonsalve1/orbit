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
    private let ringDrop = Constants.Sizes.badge / 8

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
        ZStack(alignment: .topLeading) {
            Image("incoming-ring")
                .resizable()
                .frame(width: Constants.Sizes.incoming, height: Constants.Sizes.incoming)
                .offset(y: ringDrop)

            Image("incoming-outer")
                .resizable()
                .frame(width: Constants.Sizes.incomingOuter, height: Constants.Sizes.incomingOuter)
                .rotationEffect(.degrees(-171))
                .offset(
                    x: Constants.Sizes.incomingOuterInset,
                    y: Constants.Sizes.incomingOuterInset + ringDrop
                )

            Image("incoming-dish")
                .resizable()
                .frame(width: Constants.Sizes.incomingDish, height: Constants.Sizes.incomingDish)
                .offset(
                    x: Constants.Sizes.incomingDishInset,
                    y: Constants.Sizes.incomingDishInset + ringDrop
                )
        }
        .frame(
            width: Constants.Sizes.incoming,
            height: Constants.Sizes.incoming + ringDrop * 2,
            alignment: .topLeading
        )
        .overlay(alignment: .topTrailing) {
            badge
        }
    }

    private var badge: some View {
        Text("\(count)")
            .font(Constants.Fonts.caption)
            .fontWeight(.heavy)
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
