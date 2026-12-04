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

    // MARK: - Constants

    private let highlightRadius: CGFloat = 3
    private let liveGlow: CGFloat = 3.5

    // MARK: - UI

    var body: some View {
        body(for: friend.blob)
            .overlay {
                initials
            }
            .overlay(alignment: .topTrailing) {
                newDot
            }
            .accessibilityLabel(friend.name)
    }

    @ViewBuilder
    private func body(for blob: BlobShape.Variant?) -> some View {
        if let blob {
            BlobShape(variant: blob)
                .fill(Constants.Colors.blob.shadow(.inner(color: Constants.Colors.blobHighlight, radius: highlightRadius)))
                .overlay {
                    if blob.hasStroke {
                        BlobShape(variant: blob)
                            .stroke(Constants.Colors.fieldStroke, lineWidth: Constants.Stroke.card)
                    }
                }
                .frame(width: friend.planetSize.width, height: friend.planetSize.height)
        } else {
            Circle()
                .fill(sphereFill)
                .overlay {
                    Circle()
                        .stroke(Constants.Colors.fieldStroke, lineWidth: Constants.Stroke.card)
                }
                .frame(width: friend.planetSize.width, height: friend.planetSize.height)
        }
    }

    private var sphereFill: some ShapeStyle {
        LinearGradient(
            stops: [
                .init(color: Constants.Colors.sphereTop, location: 0),
                .init(color: Constants.Colors.sphereMiddle, location: 0.52),
                .init(color: Constants.Colors.blob, location: 1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .shadow(.inner(color: Constants.Colors.highlight, radius: highlightRadius))
    }

    private var initials: some View {
        HStack(spacing: Constants.Padding.liveDotGap) {
            if friend.hereNow {
                Circle()
                    .fill(Constants.Colors.accent)
                    .frame(width: friend.ring.liveDotSize, height: friend.ring.liveDotSize)
                    .shadow(color: Constants.Colors.accent, radius: liveGlow)
            }

            Text(friend.name.initials)
                .font(friend.ring.initialsFont)
                .foregroundStyle(Constants.Colors.textPrimary)
                .opacity(friend.ring == .outer ? Constants.Opacity.outerName : 1)
        }
    }

    @ViewBuilder
    private var newDot: some View {
        if friend.hasNew {
            Circle()
                .fill(Constants.Colors.accent)
                .frame(width: Constants.Sizes.newDot, height: Constants.Sizes.newDot)
        }
    }

}

extension PlanetView {

    struct Glow: View {

        // MARK: - Properties

        let friend: Friend

        // MARK: - UI

        var body: some View {
            let opacity = friend.blob == nil ? Constants.Opacity.planetGlow : Constants.Opacity.blobGlow
            let spread = friend.blob == nil ? friend.ring.glowSpread : Constants.Sizes.blobGlowSpread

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
                        endRadius: friend.ring.planetSize * spread / 2
                    )
                )
                .frame(width: friend.ring.planetSize * spread, height: friend.ring.planetSize * spread)
                .allowsHitTesting(false)
        }

    }

}

#Preview {
    PlanetView(
        friend: Friend(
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
