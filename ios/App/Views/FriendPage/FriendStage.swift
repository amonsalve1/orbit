//
//  FriendStage.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct FriendStage: View {

    // MARK: - Properties

    let page: FriendPage
    let sendText: String
    let signalText: String
    let launchTitle: String?
    let overlapText: String?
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
            glows
            leaderLines
            planet
            dots
            orbitingMoons
            readouts
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .frame(maxWidth: .infinity)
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
        .position(center)
    }

    private var leaderLines: some View {
        Path { path in
            for (start, end) in leaders {
                path.move(to: start)
                path.addLine(to: end)
            }
        }
        .stroke(Constants.Colors.highlight, lineWidth: Constants.Stroke.card)
    }

    private var planet: some View {
        ZStack {
            GlassPlanet(
                text: page.name.initials,
                glow: page.mood?.color ?? Constants.Colors.moodUnknown,
                size: Constants.Sizes.friendPhoto
            )

            Image("friend-ring")
                .resizable()
                .frame(width: Constants.Sizes.friendRing, height: Constants.Sizes.friendRing)
                .rotationEffect(.degrees(-27.94))
        }
        .position(center)
    }

    private var dots: some View {
        ForEach(leaderDots.indices, id: \.self) { index in
            Image("leader-dot")
                .resizable()
                .frame(width: Constants.Sizes.liveDot, height: Constants.Sizes.liveDot)
                .position(leaderDots[index])
        }
    }

    private var orbitingMoons: some View {
        ForEach(moons.indices, id: \.self) { index in
            Image(moons[index].0)
                .resizable()
                .frame(width: Constants.Sizes.stageMoon, height: Constants.Sizes.stageMoon)
                .position(moons[index].1)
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

            ReadoutLink(
                title: contactTitle,
                value: signalText,
                actionTitle: logAction,
                alignment: .leading,
                action: onLog
            )
                .frame(width: 160, alignment: .leading)
                .offset(x: 35, y: 289)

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
            }
        }
    }

}
