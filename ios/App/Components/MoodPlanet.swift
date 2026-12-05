//
//  MoodPlanet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct MoodPlanet: View {

    // MARK: - Properties

    let mood: Mood
    let size: CGFloat
    var initials: String?
    var faceAmount: Double?
    var isYou = false
    var initialsScale: CGFloat = 0.3
    var rimAmount: Double?

    // MARK: - Constants

    fileprivate static let glowOpacity: Double = 0.62
    fileprivate static let glowRadius: CGFloat = 0.11

    // MARK: - UI

    var body: some View {
        ZStack {
            skin

            Rim(mood: mood, size: size, isYou: isYou, amount: rimAmount)

            MoodFace(family: family)
                .opacity(resolvedFace)

            if let initials {
                Text(initials)
                    .font(Constants.Fonts.planetInitials(size * initialsScale))
                    .foregroundStyle(Constants.Colors.planetInk)
                    .opacity(1 - resolvedFace)
            }
        }
        .frame(width: size, height: size)
        .shadow(color: mood.color.opacity(Self.glowOpacity), radius: size * Self.glowRadius)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(initials ?? mood.title)
    }

    private var family: MoodFamily {
        mood.family
    }

    private var resolvedFace: Double {
        faceAmount ?? (initials == nil ? 1 : 0)
    }

    private var skin: some View {
        ZStack {
            RadialGradient(
                colors: [
                    mood.color.mixed(with: Constants.Colors.skinShadow, amount: 0.52),
                    mood.color.mixed(with: Constants.Colors.skinDeep, amount: 0.14)
                ],
                center: UnitPoint(x: 0.5, y: 0.58),
                startRadius: 0,
                endRadius: size * 0.63
            )

            RadialGradient(
                stops: [
                    .init(color: .white.opacity(0.24), location: 0),
                    .init(color: .white.opacity(0.04), location: 0.65),
                    .init(color: .clear, location: 1)
                ],
                center: UnitPoint(x: 0.36, y: 0.26),
                startRadius: 0,
                endRadius: size * 0.45
            )
        }
        .clipShape(MoodShape(family: family))
        .scaleEffect(family.skinScale)
    }

}

extension MoodPlanet {

    struct Rim: View {

        // MARK: - Properties

        let mood: Mood
        let size: CGFloat
        var isYou = false
        var amount: Double?

        // MARK: - Constants

        private let largeSize: CGFloat = 60
        private let smallRim: CGFloat = 0.032
        private let largeRim: CGFloat = 0.018
        private let innerGlow: CGFloat = 0.13
        private let innerBlur: CGFloat = 0.025

        // MARK: - UI

        var body: some View {
            ZStack {
                MoodShape(family: mood.family)
                    .stroke(color, lineWidth: size * innerGlow)
                    .blur(radius: size * innerBlur)
                    .opacity(0.3)
                    .clipShape(MoodShape(family: mood.family))

                MoodShape(family: mood.family)
                    .stroke(color, lineWidth: size * width)
            }
            .scaleEffect(mood.family.skinScale)
        }

        private var color: Color {
            isYou ? Constants.Colors.planetInk.mixed(with: mood.color, amount: 0.85) : mood.color.mixed(with: .white, amount: 0.62)
        }

        private var width: CGFloat {
            smallRim + (largeRim - smallRim) * (amount ?? (size < largeSize ? 0 : 1))
        }

    }

    struct Photo<Content: View>: View {

        // MARK: - Properties

        let mood: Mood
        let size: CGFloat
        @ViewBuilder let content: Content

        // MARK: - UI

        var body: some View {
            ZStack {
                content
                    .frame(width: size, height: size)
                    .clipShape(MoodShape(family: mood.family))
                    .scaleEffect(mood.family.skinScale)

                Rim(mood: mood, size: size)
            }
            .frame(width: size, height: size)
            .shadow(color: mood.color.opacity(MoodPlanet.glowOpacity), radius: size * MoodPlanet.glowRadius)
        }

    }

}

#Preview {
    VStack(spacing: 24) {
        HStack(spacing: 18) {
            ForEach(Mood.allCases.filter { [.happy, .excited, .okay, .tired, .sad].contains($0) }, id: \.self) { mood in
                MoodPlanet(mood: mood, size: 44, initials: "MO")
            }
        }

        HStack(spacing: 18) {
            MoodPlanet(mood: .okay, size: 120)
            MoodPlanet(mood: .happy, size: 73, initials: "you", isYou: true)
        }
    }
    .padding(40)
    .background(Constants.Colors.background)
}
