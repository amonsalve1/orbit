//
//  PulseRings.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct PulseRings: View {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let size: CGFloat

    // MARK: - Constants

    private let innerWidth: CGFloat = 0.5
    private let outerWidth: CGFloat = 0.8

    // MARK: - UI

    var body: some View {
        ZStack {
            ring(scale: Constants.Sizes.pulseRingInner, width: innerWidth)

            ring(scale: Constants.Sizes.pulseRingOuter, width: outerWidth)

            if !reduceMotion {
                wave
            }
        }
        .allowsHitTesting(false)
    }

    private var wave: some View {
        Circle()
            .stroke(Constants.Colors.accent, lineWidth: Constants.Stroke.card)
            .frame(width: size, height: size)
            .phaseAnimator([false, true]) { content, isExpanded in
                content
                    .scaleEffect(isExpanded ? Constants.Sizes.pulseRingWave : 1)
                    .opacity(isExpanded ? 0 : 0.8)
            } animation: { isExpanded in
                isExpanded ? Constants.Motion.wave : nil
            }
    }

    // MARK: - Supporting

    private func ring(scale: CGFloat, width: CGFloat) -> some View {
        Circle()
            .stroke(Constants.Colors.accent, lineWidth: width)
            .frame(width: size * scale, height: size * scale)
    }

}

#Preview {
    PulseRings(size: 41)
        .padding(60)
        .background(Constants.Colors.background)
}
