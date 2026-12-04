//
//  TransmissionStage.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct TransmissionStage: View {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isSpinning = false

    let item: CatalogItem
    var isLocked = false

    // MARK: - Constants

    private let ringAngle: Double = 45.95
    private let stageOffset: CGFloat = -3.2
    private let haloStops: [(opacity: Double, location: CGFloat)] = [(0.64, 0), (0.4608, 0.44), (0.1152, 0.74), (0, 1)]
    private let lockedBlur: CGFloat = 18
    private let smallMoonOffset = CGSize(width: 31.9, height: -116.8)
    private let largeMoonOffset = CGSize(width: 96.9, height: 72.2)
    private let warmMoonOffset = CGSize(width: -103.6, height: -41.3)

    // MARK: - UI

    var body: some View {
        planet
            .background {
                orbits
                    .offset(y: stageOffset)
            }
            .onAppear {
                isSpinning = !reduceMotion
            }
    }

    private var planet: some View {
        ZStack {
            Image(item.kind.orb)
                .resizable()

            AsyncImage(url: item.imageUrl?.mediaURL) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color.clear
            }
        }
        .frame(width: Constants.Sizes.transmissionPlanet, height: Constants.Sizes.transmissionPlanet)
        .blur(radius: isLocked ? lockedBlur : 0)
        .clipShape(Circle())
    }

    private var orbits: some View {
        ZStack {
            halo
                .phaseAnimator(reduceMotion ? [1] : [Constants.Motion.haloLow, Constants.Motion.haloHigh]) { content, breath in
                    content
                        .scaleEffect(breath)
                } animation: { _ in
                    Constants.Motion.haloBreath
                }

            image("transmission-orbit-outer", size: Constants.Sizes.transmissionOrbitOuter)

            image("transmission-orbit-inner", size: Constants.Sizes.transmissionOrbitInner)

            image("transmission-ring", size: Constants.Sizes.transmissionRing)
                .rotationEffect(.degrees(ringAngle + (isSpinning ? 360 : 0)))
                .animation(isSpinning ? Constants.Motion.ringSpin : nil, value: isSpinning)

            moons
                .rotationEffect(.degrees(isSpinning ? 360 : 0))
                .animation(isSpinning ? Constants.Motion.moonOrbit : nil, value: isSpinning)
        }
    }

    private var moons: some View {
        ZStack {
            image("transmission-moon-small", size: Constants.Sizes.transmissionMoonSmall)
                .offset(smallMoonOffset)

            image("transmission-moon-large", size: Constants.Sizes.transmissionMoonLarge)
                .offset(largeMoonOffset)

            image("transmission-moon-warm", size: Constants.Sizes.transmissionMoonWarm)
                .offset(warmMoonOffset)
        }
        .frame(width: Constants.Sizes.transmissionOrbitOuter, height: Constants.Sizes.transmissionOrbitOuter)
    }

    private var halo: some View {
        Circle()
            .fill(
                RadialGradient(
                    stops: haloStops.map { Gradient.Stop(color: item.kind.halo.opacity($0.opacity), location: $0.location) },
                    center: .center,
                    startRadius: 0,
                    endRadius: Constants.Sizes.transmissionHalo / 2
                )
            )
            .frame(width: Constants.Sizes.transmissionHalo, height: Constants.Sizes.transmissionHalo)
    }

    // MARK: - Supporting

    private func image(_ name: String, size: CGFloat) -> some View {
        Image(name)
            .resizable()
            .frame(width: size, height: size)
    }

}

#Preview {
    TransmissionStage(
        item: CatalogItem(id: 101, imageUrl: nil, kind: .game, subtitle: "Supergiant", title: "Hades II")
    )
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Constants.Colors.background)
}
