//
//  JellyModifier.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct JellyModifier: ViewModifier {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let amount: CGFloat
    let period: Double
    let phase: Double
    let isPaused: Bool

    // MARK: - UI

    @ViewBuilder
    func body(content: Content) -> some View {
        if amount == 0 || reduceMotion {
            content
        } else {
            TimelineView(.animation(minimumInterval: Constants.Motion.ambientInterval, paused: isPaused)) { context in
                let squash = amount * CGFloat(cos((context.date.timeIntervalSinceReferenceDate / period + phase) * 2 * .pi))

                content
                    .scaleEffect(x: 1 + squash, y: 1 - squash)
            }
        }
    }

}

extension View {

    func jelly(amount: CGFloat, period: Double, phase: Double = 0, isPaused: Bool = false) -> some View {
        modifier(JellyModifier(amount: amount, period: period, phase: phase, isPaused: isPaused))
    }

}
