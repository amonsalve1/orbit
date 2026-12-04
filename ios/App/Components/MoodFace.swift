//
//  MoodFace.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct MoodFace: View {

    // MARK: - Properties

    let family: MoodFamily

    // MARK: - Constants

    private let box: CGFloat = 100
    private let lineWidth: CGFloat = 4
    private let glow: CGFloat = 0.05

    // MARK: - UI

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width, proxy.size.height) / box

            ZStack {
                strokes(scale: scale)
                    .stroke(
                        Constants.Colors.planetInk,
                        style: StrokeStyle(lineWidth: lineWidth * scale, lineCap: .round)
                    )

                dots(scale: scale)
                    .fill(Constants.Colors.planetInk)
            }
            .shadow(color: Constants.Colors.planetInk.opacity(0.9), radius: proxy.size.width * glow)
        }
        .allowsHitTesting(false)
    }

    // MARK: - Supporting

    private func strokes(scale: CGFloat) -> Path {
        var path = Path()

        func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: x * scale, y: y * scale)
        }

        switch family {
        case .bright:
            path.move(to: point(32, 53))
            path.addQuadCurve(to: point(46, 53), control: point(39, 43))
            path.move(to: point(54, 53))
            path.addQuadCurve(to: point(68, 53), control: point(61, 43))
        case .stretched:
            path.move(to: point(31, 50))
            path.addLine(to: point(44, 50))
            path.move(to: point(56, 50))
            path.addLine(to: point(69, 50))
        case .heavy:
            path.move(to: point(33, 50))
            path.addQuadCurve(to: point(46, 52), control: point(40, 58))
            path.move(to: point(54, 52))
            path.addQuadCurve(to: point(67, 50), control: point(60, 58))
        case .buzzing, .steady:
            break
        }

        return path
    }

    private func dots(scale: CGFloat) -> Path {
        let (radius, left, right): (CGFloat, CGPoint, CGPoint) = switch family {
        case .buzzing:
            (5.4, CGPoint(x: 38, y: 49), CGPoint(x: 62, y: 49))
        case .steady:
            (3.6, CGPoint(x: 39, y: 50), CGPoint(x: 61, y: 50))
        default:
            (0, .zero, .zero)
        }

        var path = Path()
        guard radius > 0 else { return path }
        for center in [left, right] {
            path.addEllipse(
                in: CGRect(
                    x: (center.x - radius) * scale,
                    y: (center.y - radius) * scale,
                    width: radius * 2 * scale,
                    height: radius * 2 * scale
                )
            )
        }
        return path
    }

}
