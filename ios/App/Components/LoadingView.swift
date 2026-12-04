//
//  LoadingView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

struct LoadingView: View {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // MARK: - Constants

    private let moons: [(color: Color, radius: CGFloat, period: Double, phase: Double)] = [
        (Constants.Colors.layerBook, 22, 1.6, 0),
        (Constants.Colors.layerGame, 32, 2.4, 120),
        (Constants.Colors.layerMusic, 42, 3.2, 240)
    ]
    private let ringDash: [CGFloat] = [3, 3]
    private let label = "loading"

    // MARK: - UI

    var body: some View {
        TimelineView(.animation(minimumInterval: Constants.Motion.ambientInterval, paused: reduceMotion)) { context in
            let time = context.date.timeIntervalSinceReferenceDate

            ZStack {
                ForEach(moons.indices, id: \.self) { index in
                    Circle()
                        .stroke(Constants.Colors.ringLine, style: StrokeStyle(lineWidth: Constants.Stroke.hairline, dash: ringDash))
                        .frame(width: moons[index].radius * 2, height: moons[index].radius * 2)
                }

                Circle()
                    .fill(Constants.Colors.sphereTop)
                    .overlay {
                        Circle()
                            .stroke(Constants.Colors.fieldStroke, lineWidth: Constants.Stroke.hairline)
                    }
                    .frame(width: Constants.Sizes.loaderCore, height: Constants.Sizes.loaderCore)

                ForEach(moons.indices, id: \.self) { index in
                    moon(index, time: time)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Constants.Colors.background)
        .accessibilityLabel(label)
    }

    // MARK: - Supporting

    private func moon(_ index: Int, time: Double) -> some View {
        let moon = moons[index]
        let degrees = moon.phase + (reduceMotion ? 0 : time / moon.period * 360)
        let angle = degrees * .pi / 180

        return Circle()
            .fill(moon.color)
            .frame(width: Constants.Sizes.ringDot, height: Constants.Sizes.ringDot)
            .shadow(color: moon.color, radius: Constants.Sizes.ringDot)
            .offset(x: moon.radius * CGFloat(cos(angle)), y: moon.radius * CGFloat(sin(angle)))
    }

}

#Preview {
    LoadingView()
}
