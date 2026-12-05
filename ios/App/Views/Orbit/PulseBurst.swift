//
//  PulseBurst.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct PulseBurst: View {

    // MARK: - Properties

    let start: CGPoint
    let end: CGPoint
    let trigger: Int

    // MARK: - Constants

    private let waves = 3

    // MARK: - UI

    var body: some View {
        ZStack {
            ForEach(0..<waves, id: \.self) { index in
                wave(delay: Double(index) * Constants.Motion.pulseWaveStagger)
            }

            dot
        }
        .allowsHitTesting(false)
    }

    private var dot: some View {
        Circle()
            .fill(Constants.Colors.pulse)
            .frame(width: Constants.Sizes.pulseDot, height: Constants.Sizes.pulseDot)
            .shadow(color: Constants.Colors.pulse, radius: Constants.Sizes.pulseDotGlow)
            .keyframeAnimator(initialValue: 0.0, trigger: trigger) { content, progress in
                let travel = min(progress * 2, 1)

                content
                    .opacity(progress == 0 ? 0 : min((1 - progress) * 2, 1))
                    .position(x: start.x + (end.x - start.x) * travel, y: start.y + (end.y - start.y) * travel)
            } keyframes: { _ in
                LinearKeyframe(1.0, duration: Constants.Motion.pulseFlight, timingCurve: Constants.Motion.pulseFlightCurve)
            }
    }

    // MARK: - Supporting

    private func wave(delay: Double) -> some View {
        Circle()
            .stroke(Constants.Colors.pulse, lineWidth: Constants.Stroke.pulse)
            .frame(width: Constants.Sizes.pulseWave, height: Constants.Sizes.pulseWave)
            .keyframeAnimator(initialValue: 0.0, trigger: trigger) { content, progress in
                let spread = Constants.Motion.pulseWaveEnd - Constants.Motion.pulseWaveStart

                content
                    .scaleEffect(Constants.Motion.pulseWaveStart + spread * progress)
                    .opacity(progress == 0 ? 0 : Constants.Motion.pulseWaveOpacity * (1 - progress))
            } keyframes: { _ in
                LinearKeyframe(0.0, duration: delay)
                LinearKeyframe(1.0, duration: Constants.Motion.pulseWaveDuration, timingCurve: .easeOut)
            }
            .position(end)
    }

}

#Preview {
    PulseBurst(start: CGPoint(x: 60, y: 300), end: CGPoint(x: 220, y: 120), trigger: 0)
        .background(Constants.Colors.background)
}
