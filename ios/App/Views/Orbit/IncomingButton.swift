//
//  IncomingButton.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct IncomingButton: View {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isSweeping = false

    let count: Int
    let action: () -> Void

    // MARK: - Constants

    private let title = "INCOMING"
    private let ringDrop = Constants.Sizes.badge / 8
    private let sweepStart: Double = -90

    // MARK: - UI

    var body: some View {
        Button(action: action) {
            VStack(spacing: Constants.Padding.cardSpacing) {
                dish
                label
            }
        }
        .buttonStyle(PressButtonStyle())
        .onAppear {
            isSweeping = !reduceMotion
        }
    }

    private var dish: some View {
        ZStack {
            Circle()
                .fill(Constants.Colors.radar)

            Circle()
                .fill(sweep)
                .rotationEffect(.degrees(isSweeping ? 360 : 0))
                .animation(isSweeping ? Constants.Motion.sweep : nil, value: isSweeping)

            Circle()
                .stroke(Constants.Colors.accent.opacity(Constants.Opacity.radarRing), lineWidth: Constants.Stroke.card)
                .frame(width: Constants.Sizes.incomingInner, height: Constants.Sizes.incomingInner)

            Image("incoming-dish")
                .resizable()
                .frame(width: Constants.Sizes.incomingDish, height: Constants.Sizes.incomingDish)
                .phaseAnimator(reduceMotion ? [0] : [-Constants.Motion.dishWobble, Constants.Motion.dishWobble]) { content, angle in
                    content
                        .rotationEffect(.degrees(angle))
                } animation: { _ in
                    Constants.Motion.wobble
                }

            Image("incoming-ring")
                .resizable()
        }
        .frame(width: Constants.Sizes.incoming, height: Constants.Sizes.incoming)
        .padding(.vertical, ringDrop)
        .overlay(alignment: .topTrailing) {
            badge
        }
    }

    private var sweep: AngularGradient {
        AngularGradient(
            stops: [
                .init(color: .clear, location: 0),
                .init(color: .clear, location: Constants.Motion.sweepFade),
                .init(color: Constants.Colors.accent.opacity(Constants.Opacity.radarSweep), location: 1)
            ],
            center: .center,
            angle: .degrees(sweepStart)
        )
    }

    private var badge: some View {
        Text("\(count)")
            .font(Constants.Fonts.caption)
            .fontWeight(.heavy)
            .foregroundStyle(Constants.Colors.textOnHighlight)
            .frame(width: Constants.Sizes.badge, height: Constants.Sizes.badge)
            .background(Constants.Colors.accent, in: Circle())
            .contentTransition(.numericText(value: Double(count)))
            .motion(Constants.Motion.press, value: count)
            .transition(.scale.combined(with: .opacity))
    }

    private var label: some View {
        Text(title)
            .font(Constants.Fonts.incoming)
            .foregroundStyle(Constants.Colors.accent)
    }

}

#Preview {
    IncomingButton(count: 2) {}
        .padding()
        .background(Constants.Colors.background)
}
