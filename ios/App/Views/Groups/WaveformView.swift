//
//  WaveformView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct WaveformView: View {

    // MARK: - Properties

    let levels: [Float]
    var isLive = false

    // MARK: - Constants

    private let barCount = 40
    private let barWidth: CGFloat = 2

    // MARK: - UI

    var body: some View {
        GeometryReader { proxy in
            HStack(alignment: .center, spacing: (proxy.size.width - barWidth * CGFloat(barCount)) / CGFloat(barCount)) {
                ForEach(Array(sampled.enumerated()), id: \.offset) { _, level in
                    Capsule()
                        .fill(isLive ? Constants.Colors.textPrimary : Constants.Colors.textMuted)
                        .frame(width: barWidth, height: max(barWidth, proxy.size.height * CGFloat(level)))
                }
            }
            .frame(maxHeight: .infinity)
            .motion(Constants.Motion.levels, value: levels.count)
        }
    }

    // MARK: - Supporting

    private var sampled: [Float] {
        if isLive {
            let tail = levels.suffix(barCount)
            return Array(repeating: 0.1, count: barCount - tail.count) + tail
        }
        guard !levels.isEmpty else { return Array(repeating: 0.1, count: barCount) }
        return (0..<barCount).map { index in
            levels[min(levels.count - 1, index * levels.count / barCount)]
        }
    }

}
