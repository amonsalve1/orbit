//
//  OrbitMapView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/29/26.
//

import SwiftUI

struct OrbitMapView: View {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var viewModel: OrbitView.ViewModel
    let onFocus: (Friend, CGPoint) -> Void

    // MARK: - Constants

    private let labelAngle: Double = -58.5
    private let labelGap: Double = 22
    private let youRingAngle: Double = -117
    private let youHighlightRadius: CGFloat = 10.65
    private let ringDots: [(Ring, Double)] = [
        (.inner, 150.9), (.inner, 90), (.middle, 43.9), (.outer, -13.5), (.outer, -133.8), (.outer, 120.2)
    ]
    private let youHaloAngle: Double = 45.95
    private let outerDash: [CGFloat] = [4, 3]
    private let innerDash: [CGFloat] = [7, 4, 1.5, 4]
    private let nebulaVioletOffset = CGPoint(x: -68.5, y: -74.5)
    private let nebulaTealOffset = CGPoint(x: 41.5, y: 57.5)
    private let nebulaMintOffset = CGPoint(x: -75.5, y: -89.5)

    // MARK: - UI

    var body: some View {
        GeometryReader { proxy in
            let scale = proxy.size.width / Constants.Sizes.mapWidth
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let origin = proxy.frame(in: .named(Constants.Motion.cameraSpace)).origin

            ZStack {
                nebulas(center: center, scale: scale)

                ForEach(Ring.allCases, id: \.self) { ring in
                    glows(in: ring, center: center, scale: scale)
                }

                ForEach(Ring.allCases, id: \.self) { ring in
                    ringLine(ring, scale: scale)
                        .position(center)
                }

                satellites(center: center, scale: scale)

                you
                    .position(center)

                ForEach(Ring.allCases, id: \.self) { ring in
                    planets(in: ring, center: center, scale: scale, origin: origin)
                }

                ForEach(Ring.allCases, id: \.self) { ring in
                    ringLabel(ring)
                        .position(point(on: ring, degrees: labelAngle, center: center, scale: scale))
                }
            }
        }
    }

    private var you: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Constants.Colors.youGlow, .clear],
                        center: .center,
                        startRadius: Constants.Sizes.youSphere / 2,
                        endRadius: Constants.Sizes.youGlow / 2
                    )
                )
                .frame(width: Constants.Sizes.youGlow, height: Constants.Sizes.youGlow)

            Circle()
                .fill(youFill)
                .overlay {
                    Circle()
                        .stroke(Constants.Colors.fieldStroke, lineWidth: Constants.Stroke.hairline)
                }
                .frame(width: Constants.Sizes.youSphere, height: Constants.Sizes.youSphere)

            Image("you-halo")
                .resizable()
                .frame(width: Constants.Sizes.youHalo, height: Constants.Sizes.youHalo)
                .rotationEffect(.degrees(youHaloAngle))

            Image("you-ring")
                .resizable()
                .frame(width: Constants.Sizes.youRing, height: Constants.Sizes.youRing)
                .rotationEffect(.degrees(youRingAngle))
        }
        .allowsHitTesting(false)
    }

    private var youFill: some ShapeStyle {
        LinearGradient(
            stops: [
                .init(color: Constants.Colors.sphereTop, location: 0),
                .init(color: Constants.Colors.sphereMiddle, location: 0.52),
                .init(color: Constants.Colors.blob, location: 1)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .shadow(.inner(color: Constants.Colors.youHighlight, radius: youHighlightRadius))
    }

    // MARK: - Supporting

    private func nebulas(center: CGPoint, scale: CGFloat) -> some View {
        ZStack {
            nebula(Constants.Colors.nebulaViolet, size: Constants.Sizes.nebulaViolet)
                .position(offset(center, by: nebulaVioletOffset, scale: scale))

            nebula(Constants.Colors.nebulaTeal, size: Constants.Sizes.nebula)
                .position(offset(center, by: nebulaTealOffset, scale: scale))

            nebula(Constants.Colors.nebulaMint, size: Constants.Sizes.nebula)
                .position(offset(center, by: nebulaMintOffset, scale: scale))
        }
        .phaseAnimator(reduceMotion ? [1] : [1, Constants.Motion.nebulaBreath]) { content, breath in
            content
                .scaleEffect(breath)
                .opacity(2 - breath)
        } animation: { _ in
            Constants.Motion.breathe
        }
        .allowsHitTesting(false)
    }

    private func satellites(center: CGPoint, scale: CGFloat) -> some View {
        TimelineView(.animation(minimumInterval: Constants.Motion.ambientInterval, paused: isAmbientPaused)) { context in
            let time = context.date.timeIntervalSinceReferenceDate

            ZStack {
                ForEach(ringDots.indices, id: \.self) { index in
                    let ring = ringDots[index].0
                    let degrees = ringDots[index].1 + (isAmbientPaused ? 0 : time * 360 / period(of: ring))

                    Circle()
                        .fill(Constants.Colors.highlight)
                        .frame(width: Constants.Sizes.ringDot, height: Constants.Sizes.ringDot)
                        .position(point(on: ring, degrees: degrees, center: center, scale: scale))
                }
            }
        }
        .allowsHitTesting(false)
    }

    private var isAmbientPaused: Bool {
        reduceMotion || viewModel.focusedFriend != nil
    }

    private func period(of ring: Ring) -> Double {
        switch ring {
        case .inner:
            Constants.Motion.satelliteInner
        case .middle:
            Constants.Motion.satelliteMiddle
        case .outer:
            Constants.Motion.satelliteOuter
        }
    }

    private func nebula(_ color: Color, size: CGFloat) -> some View {
        Circle()
            .fill(RadialGradient(colors: [color, .clear], center: .center, startRadius: 0, endRadius: size / 2))
            .frame(width: size, height: size)
    }

    private func ringLine(_ ring: Ring, scale: CGFloat) -> some View {
        let diameter = ring.radius * 2 * scale
        let isOuter = ring == .outer

        return Circle()
            .stroke(
                isOuter ? Constants.Colors.fieldStroke : Constants.Colors.highlight,
                style: StrokeStyle(
                    lineWidth: isOuter ? Constants.Stroke.hairline : Constants.Stroke.card,
                    dash: isOuter ? outerDash : innerDash
                )
            )
            .frame(width: diameter, height: diameter)
            .allowsHitTesting(false)
    }

    private func ringLabel(_ ring: Ring) -> some View {
        Text(ring.label)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .padding(.horizontal, Constants.Padding.ringLabelHorizontal)
            .padding(.vertical, Constants.Padding.planetLabel)
            .allowsHitTesting(false)
    }

    private func glows(in ring: Ring, center: CGPoint, scale: CGFloat) -> some View {
        let friends = viewModel.friends(in: ring)

        return ForEach(Array(friends.enumerated()), id: \.element.id) { index, friend in
            PlanetView.Glow(friend: friend)
                .opacity(viewModel.focusedFriend == nil || viewModel.focusedFriend == friend ? 1 : 0)
                .position(position(index: index, count: friends.count, ring: ring, center: center, scale: scale))
        }
    }

    private func planets(in ring: Ring, center: CGPoint, scale: CGFloat, origin: CGPoint) -> some View {
        let friends = viewModel.friends(in: ring)

        return ForEach(Array(friends.enumerated()), id: \.element.id) { index, friend in
            let point = position(index: index, count: friends.count, ring: ring, center: center, scale: scale)

            PlanetView(friend: friend)
                .opacity(viewModel.focusedFriend == nil || viewModel.focusedFriend == friend ? 1 : 0)
                .onTapGesture {
                    onFocus(friend, CGPoint(x: origin.x + point.x, y: origin.y + point.y))
                }
                .onLongPressGesture {
                    viewModel.sendPulse(to: friend)
                }
                .background {
                    if viewModel.pulsedFriend == friend {
                        PulseRings(size: friend.ring.planetSize)
                            .transition(.scale(scale: 0.6).combined(with: .opacity))
                    }
                }
                .overlay(alignment: .bottom) {
                    if viewModel.pulsedFriend == friend {
                        pulsePill(viewModel.pulseText(for: friend))
                            .fixedSize()
                            .offset(y: Constants.Sizes.pulsePillOffset)
                            .transition(.offset(y: -6).combined(with: .opacity))
                    }
                }
                .motion(Constants.Motion.select, value: viewModel.pulsedFriend)
                .position(point)
        }
    }

    private func pulsePill(_ text: String) -> some View {
        HStack(spacing: Constants.Padding.planetLabel) {
            Circle()
                .fill(Constants.Colors.accent)
                .frame(width: Constants.Sizes.liveDotOuter, height: Constants.Sizes.liveDotOuter)
                .shadow(color: Constants.Colors.accent, radius: Constants.Padding.planetLabel)

            Text(text)
                .font(Constants.Fonts.tabLabel)
                .fontWeight(.bold)
                .foregroundStyle(Constants.Colors.textPrimary)
        }
        .padding(.horizontal, Constants.Padding.ringLabelHorizontal)
        .padding(.vertical, Constants.Padding.planetLabel)
        .background(Constants.Colors.blob, in: Capsule())
        .overlay {
            Capsule()
                .stroke(Constants.Colors.textMuted, lineWidth: Constants.Stroke.card)
        }
    }

    private func offset(_ center: CGPoint, by offset: CGPoint, scale: CGFloat) -> CGPoint {
        CGPoint(x: center.x + offset.x * scale, y: center.y + offset.y * scale)
    }

    private func point(on ring: Ring, degrees: Double, center: CGPoint, scale: CGFloat) -> CGPoint {
        let angle = degrees * .pi / 180
        let radius = ring.radius * scale
        return CGPoint(x: center.x + radius * CGFloat(cos(angle)), y: center.y + radius * CGFloat(sin(angle)))
    }

    private func position(index: Int, count: Int, ring: Ring, center: CGPoint, scale: CGFloat) -> CGPoint {
        let sweep = 360 - labelGap * 2
        let degrees = labelAngle + labelGap + sweep * (Double(index) + 0.5) / Double(max(count, 1))
        return point(on: ring, degrees: degrees, center: center, scale: scale)
    }

}

#Preview {
    OrbitMapView(viewModel: OrbitView.ViewModel()) { _, _ in }
}
