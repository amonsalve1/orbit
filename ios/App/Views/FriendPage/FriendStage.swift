//
//  FriendStage.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct FriendStage: View {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isRevealed = false
    @State private var isSpinning = false

    let name: String
    let mood: Mood
    let avatarUrl: String?
    let flipLabel: String
    let isFlipped: Bool
    let isActive: Bool
    let flight: FriendPageView.Flight?
    let sendText: String
    let signalText: String
    let launchTitle: String?
    let overlapText: String?
    let moonItems: [CatalogItem]
    let onFlip: () -> Void
    let onSend: () -> Void
    let onLog: () -> Void
    let onPlan: () -> Void

    // MARK: - Constants

    private let sendTitle = "send capsule"
    private let contactTitle = "last contact"
    private let sendAction = "send"
    private let logAction = "log"
    private let planAction = "plan"
    private let width: CGFloat = 393
    private let height: CGFloat = 390
    private let center = CGPoint(x: 196.5, y: 168)
    private let leaders: [(CGPoint, CGPoint)] = [
        (CGPoint(x: 293, y: 43), CGPoint(x: 189, y: 175)),
        (CGPoint(x: 72.6, y: 281.8), CGPoint(x: 194.6, y: 171.8)),
        (CGPoint(x: 295.4, y: 339), CGPoint(x: 206, y: 185))
    ]
    private let leaderDots = [CGPoint(x: 241, y: 114), CGPoint(x: 146, y: 220), CGPoint(x: 232, y: 233)]
    private let moons: [(String, CGPoint)] = [
        ("orb-game", CGPoint(x: 164.5, y: 88.5)),
        ("orb-book", CGPoint(x: 278.5, y: 209.5)),
        ("orb-book", CGPoint(x: 81.5, y: 135.5)),
        ("orb-game", CGPoint(x: 219.5, y: 286.5))
    ]

    // MARK: - UI

    var body: some View {
        ZStack(alignment: .topLeading) {
            Group {
                glows
                leaderLines
            }
            .cameraFade(isPageVisible)

            planet

            Group {
                dots
                orbitingMoons
                readouts
            }
            .cameraFade(isPageVisible)
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .frame(maxWidth: .infinity)
        .onAppear {
            isRevealed = isActive
            isSpinning = !reduceMotion
        }
        .onChange(of: isActive) { _, isActive in
            if isActive {
                isRevealed = true
            }
        }
    }

    private var glows: some View {
        ZStack {
            Image("friend-glow-outer")
                .resizable()
                .frame(width: Constants.Sizes.friendGlowOuter, height: Constants.Sizes.friendGlowOuter)

            Image("friend-glow-inner")
                .resizable()
                .frame(width: Constants.Sizes.friendGlowInner, height: Constants.Sizes.friendGlowInner)
        }
        .scaleEffect(isRevealed || reduceMotion ? 1 : Constants.Motion.revealScale)
        .opacity(isRevealed ? 1 : 0)
        .animation(reveal(step: 0), value: isRevealed)
        .position(center)
    }

    private var leaderLines: some View {
        Path { path in
            for (start, end) in leaders {
                path.move(to: start)
                path.addLine(to: end)
            }
        }
        .trim(from: 0, to: isRevealed || reduceMotion ? 1 : 0)
        .stroke(Constants.Colors.highlight, lineWidth: Constants.Stroke.card)
        .opacity(isRevealed ? 1 : 0)
        .animation(reveal(step: 2, base: Constants.Motion.draw), value: isRevealed)
    }

    private var planet: some View {
        GeometryReader { proxy in
            let origin = proxy.frame(in: .named(Constants.Motion.cameraSpace)).origin
            let point = CGPoint(x: origin.x + center.x, y: origin.y + center.y)

            hero
                .position(center)
                .offset(travel(from: point))
                .animation(Constants.Motion.zoom, value: isAway)
                .preference(key: HeroPoint.self, value: flight == nil ? nil : point)
        }
    }

    private var hero: some View {
        FriendHero(
            name: name,
            mood: mood,
            avatarUrl: avatarUrl,
            label: flipLabel,
            growth: isAway ? 0 : 1,
            isFlipped: isFlipped,
            action: onFlip
        )
        .animation(Constants.Motion.morph, value: isAway)
        .saturation(isDim ? Constants.Opacity.dimSaturation : 1)
        .opacity(isDim ? Constants.Opacity.outerPlanet : 1)
        .animation(Constants.Motion.dimLift, value: isAway)
        .background {
            planetGlow
        }
        .scaleEffect(heroScale)
        .cameraFade(flight?.origin != nil || isPageVisible)
        .animation(reveal(step: 0, base: Constants.Motion.heroEntrance), value: isRevealed)
    }

    @ViewBuilder
    private var planetGlow: some View {
        if let flight, flight.origin != nil {
            PlanetView.Glow(friend: flight.friend)
                .scaleEffect(Constants.Motion.zoomScale)
                .opacity(isAway ? 1 : 0)
        }
    }

    private var isAway: Bool {
        flight?.origin != nil && flight?.isZoomed == false
    }

    private var isDim: Bool {
        isAway && flight?.friend.ring == .outer
    }

    private var heroScale: CGFloat {
        if isAway {
            return 1 / Constants.Motion.zoomScale
        }
        return flight != nil || isRevealed || reduceMotion ? 1 : Constants.Motion.revealScale
    }

    private var isPageVisible: Bool {
        flight?.isPageVisible != false
    }

    private var dots: some View {
        ForEach(leaderDots.indices, id: \.self) { index in
            Image("leader-dot")
                .resizable()
                .frame(width: Constants.Sizes.liveDot, height: Constants.Sizes.liveDot)
                .scaleEffect(isRevealed || reduceMotion ? 1 : 0)
                .opacity(isRevealed ? 1 : 0)
                .animation(reveal(step: 6 + index), value: isRevealed)
                .position(leaderDots[index])
        }
    }

    private var orbitingMoons: some View {
        ZStack(alignment: .topLeading) {
            ForEach(moons.indices, id: \.self) { index in
                moon(at: index)
                    .rotationEffect(.degrees(isSpinning ? -360 : 0))
                    .animation(isSpinning ? Constants.Motion.moonOrbit : nil, value: isSpinning)
                    .scaleEffect(isRevealed || reduceMotion ? 1 : Constants.Motion.moonStartScale)
                    .opacity(isRevealed ? 1 : 0)
                    .position(moons[index].1)
                    .rotationEffect(
                        .degrees(isRevealed || reduceMotion ? 0 : Constants.Motion.moonSweep),
                        anchor: UnitPoint(x: center.x / width, y: center.y / height)
                    )
                    .animation(reveal(step: 1 + index, base: Constants.Motion.moonSpring), value: isRevealed)
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .rotationEffect(.degrees(isSpinning ? 360 : 0), anchor: UnitPoint(x: center.x / width, y: center.y / height))
        .animation(isSpinning ? Constants.Motion.moonOrbit : nil, value: isSpinning)
    }

    @ViewBuilder
    private func moon(at index: Int) -> some View {
        if index < moonItems.count {
            MoonView(item: moonItems[index], size: Constants.Sizes.stageMoon, showsRim: false)
        } else {
            Image(moons[index].0)
                .resizable()
                .frame(width: Constants.Sizes.stageMoon, height: Constants.Sizes.stageMoon)
        }
    }

    private var readouts: some View {
        ZStack(alignment: .topLeading) {
            ReadoutLink(
                title: sendTitle,
                value: sendText,
                actionTitle: sendAction,
                alignment: .trailing,
                action: onSend
            )
                .frame(width: 182, alignment: .trailing)
                .offset(x: 155)
                .modifier(readoutReveal(step: 0))

            ReadoutLink(
                title: contactTitle,
                value: signalText,
                actionTitle: logAction,
                alignment: .leading,
                action: onLog
            )
                .frame(width: 160, alignment: .leading)
                .offset(x: 35, y: 289)
                .modifier(readoutReveal(step: 1))

            if let launchTitle, let overlapText {
                ReadoutLink(
                    title: launchTitle,
                    value: overlapText,
                    actionTitle: planAction,
                    alignment: .trailing,
                    action: onPlan
                )
                    .frame(width: 200, alignment: .trailing)
                    .offset(x: 149, y: 348)
                    .modifier(readoutReveal(step: 2))
            }
        }
    }

    // MARK: - Supporting

    private func travel(from point: CGPoint) -> CGSize {
        guard isAway, let origin = flight?.origin else { return .zero }
        return CGSize(width: origin.x - point.x, height: origin.y - point.y)
    }

    private func reveal(step: Int, base: Animation = Constants.Motion.entrance) -> Animation {
        reduceMotion ? Constants.Motion.reduced : base.delay(Constants.Motion.revealLead + Double(step) * Constants.Motion.stagger)
    }

    private func readoutReveal(step: Int) -> ReadoutReveal {
        ReadoutReveal(
            isRevealed: isRevealed,
            distance: reduceMotion ? 0 : Constants.Motion.readoutRise,
            animation: reveal(step: 8 + step)
        )
    }

}

extension FriendStage {

    struct HeroPoint: PreferenceKey {

        static let defaultValue: CGPoint? = nil

        static func reduce(value: inout CGPoint?, nextValue: () -> CGPoint?) {
            value = nextValue() ?? value
        }

    }

}
