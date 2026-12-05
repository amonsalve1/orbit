//
//  PlanetView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/29/26.
//

import SwiftUI

struct PlanetView: View {

    // MARK: - Properties

    let friend: Friend
    var phase: Double = 0
    var isPaused = false
    var pulseCount = 0

    // MARK: - UI

    var body: some View {
        MoodPlanet(mood: friend.mood ?? Mood.fallback, size: Constants.Sizes.orbitPlanet, initials: friend.name.initials)
            .jelly(amount: friend.ring.jelly, period: friend.ring.jellyPeriod, phase: phase, isPaused: isPaused)
            .overlay(alignment: .topTrailing) {
                onlineDot
            }
            .saturation(isDim ? Constants.Opacity.dimSaturation : 1)
            .opacity(isDim ? Constants.Opacity.outerPlanet : 1)
            .keyframeAnimator(initialValue: 1.0, trigger: pulseCount) { content, scale in
                content
                    .scaleEffect(scale)
            } keyframes: { _ in
                CubicKeyframe(Constants.Motion.squashLow, duration: Constants.Motion.squashIn)
                CubicKeyframe(Constants.Motion.squashHigh, duration: Constants.Motion.squashOut)
                CubicKeyframe(1.0, duration: Constants.Motion.squashSettle)
            }
            .accessibilityLabel(friend.name)
    }

    private var isDim: Bool {
        friend.ring == .outer
    }

    @ViewBuilder
    private var onlineDot: some View {
        if friend.hereNow {
            Circle()
                .fill(Constants.Colors.accent)
                .frame(width: Constants.Sizes.onlineDot, height: Constants.Sizes.onlineDot)
                .overlay {
                    Circle()
                        .stroke(Constants.Colors.background, lineWidth: Constants.Stroke.you - 1)
                }
        }
    }

}

extension PlanetView {

    struct Glow: View {

        // MARK: - Properties

        let friend: Friend

        // MARK: - UI

        var body: some View {
            let diameter = Constants.Sizes.orbitPlanet * friend.ring.glowSpread
            let opacity = Constants.Opacity.planetGlow * (friend.ring == .outer ? Constants.Opacity.outerPlanet : 1)

            Circle()
                .fill(
                    RadialGradient(
                        stops: [
                            .init(color: friend.moodColor.opacity(opacity), location: 0),
                            .init(color: friend.moodColor.opacity(opacity * 0.6), location: 0.3),
                            .init(color: friend.moodColor.opacity(0), location: 1)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: diameter / 2
                    )
                )
                .frame(width: diameter, height: diameter)
                .allowsHitTesting(false)
        }

    }

}

#Preview {
    PlanetView(
        friend: Friend(
            avatarUrl: nil,
            city: nil,
            hasNew: true,
            hereNow: true,
            id: 1,
            mood: .happy,
            name: "dani okafor",
            signalDays: 2,
            timezone: nil,
            username: "dani"
        )
    )
    .padding()
    .background(Constants.Colors.background)
}
