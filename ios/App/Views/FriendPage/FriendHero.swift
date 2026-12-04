//
//  FriendHero.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct FriendHero: View {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let name: String
    let mood: Mood
    let avatarUrl: String?
    let label: String
    let growth: Double
    let isFlipped: Bool
    let action: () -> Void

    // MARK: - Constants

    private let size = Constants.Sizes.friendPhoto
    private let perspective: CGFloat = 0.22
    private let initialsScale: CGFloat = 0.3

    // MARK: - UI

    var body: some View {
        Button(action: action) {
            planet
                .modifier(Flip(progress: isFlipped ? 1 : 0, isFlat: reduceMotion, perspective: perspective, back: photo))
                .motion(Constants.Motion.flip, value: isFlipped)
        }
        .buttonStyle(PressButtonStyle())
        .accessibilityLabel(label)
    }

    private var planet: some View {
        MoodPlanet(mood: mood, size: size, initials: name.initials, faceAmount: growth, rimAmount: growth)
    }

    private var photo: some View {
        MoodPlanet.Photo(mood: mood, size: size) {
            AsyncImage(url: avatarUrl?.mediaURL) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                placeholder
            }
        }
    }

    private var placeholder: some View {
        RadialGradient(
            colors: [Constants.Colors.planetLight, Constants.Colors.planetDark],
            center: UnitPoint(x: 0.35, y: 0.3),
            startRadius: 0,
            endRadius: size * 0.7
        )
        .overlay {
            Text(name.initials)
                .font(Constants.Fonts.planetInitials(size * initialsScale))
                .foregroundStyle(Constants.Colors.planetInk)
        }
    }

}

extension FriendHero {

    struct Flip<Back: View>: ViewModifier, Animatable {

        // MARK: - Properties

        var progress: Double
        let isFlat: Bool
        let perspective: CGFloat
        let back: Back

        var animatableData: Double {
            get { progress }
            set { progress = newValue }
        }

        // MARK: - UI

        func body(content: Content) -> some View {
            ZStack {
                content
                    .opacity(isFlat ? 1 - progress : (progress < 0.5 ? 1 : 0))

                back
                    .scaleEffect(x: isFlat ? 1 : -1)
                    .opacity(isFlat ? progress : (progress < 0.5 ? 0 : 1))
            }
            .rotation3DEffect(
                .degrees(isFlat ? 0 : progress * 180),
                axis: (x: 0, y: 1, z: 0),
                perspective: perspective
            )
        }

    }

}

#Preview {
    FriendHero(
        name: "dani okafor",
        mood: .happy,
        avatarUrl: nil,
        label: "flip",
        growth: 1,
        isFlipped: false
    ) {}
    .padding(40)
    .background(Constants.Colors.background)
}
