//
//  OrbitMapView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/29/26.
//

import SwiftUI

struct OrbitMapView: View {

    // MARK: - Properties

    var viewModel: OrbitView.ViewModel

    // MARK: - Constants


    // MARK: - UI

    var body: some View {
        GeometryReader { proxy in
            let center = CGPoint(x: proxy.size.width / 2, y: proxy.size.height / 2)
            let maxRadius = min(proxy.size.width, proxy.size.height) / 2 - Constants.Sizes.planet

            ZStack {
                ForEach(Ring.allCases, id: \.self) { ring in
                    ringLine(radius: radius(for: ring, maxRadius: maxRadius))
                        .position(center)
                }

                you
                    .position(center)

                ForEach(Ring.allCases, id: \.self) { ring in
                    planets(in: ring, center: center, radius: radius(for: ring, maxRadius: maxRadius))
                }
            }
        }
    }

    private var you: some View {
        Circle()
            .fill(Constants.Colors.planetDark)
            .frame(width: Constants.Sizes.you, height: Constants.Sizes.you)
            .overlay {
                Circle()
                    .stroke(Constants.Colors.highlight, lineWidth: Constants.Stroke.you)
            }
            .shadow(color: Constants.Colors.highlight.opacity(0.5), radius: Constants.Sizes.you * 0.2)
    }

    // MARK: - Supporting

    private func ringLine(radius: CGFloat) -> some View {
        Circle()
            .stroke(Constants.Colors.ringLine)
            .frame(width: radius * 2, height: radius * 2)
    }

    private func planets(in ring: Ring, center: CGPoint, radius: CGFloat) -> some View {
        let friends = viewModel.friends(in: ring)

        return ForEach(Array(friends.enumerated()), id: \.element.id) { index, friend in
            PlanetView(friend: friend)
                .onTapGesture {
                    viewModel.selectedFriend = friend
                }
                .onLongPressGesture {
                    Task { await viewModel.sendPulse(to: friend) }
                }
                .position(position(index: index, count: friends.count, ring: ring, center: center, radius: radius))
        }
    }

    private func radius(for ring: Ring, maxRadius: CGFloat) -> CGFloat {
        switch ring {
        case .inner:
            maxRadius * 0.4
        case .middle:
            maxRadius * 0.7
        case .outer:
            maxRadius
        }
    }

    private func position(index: Int, count: Int, ring: Ring, center: CGPoint, radius: CGFloat) -> CGPoint {
        let offset: Double = switch ring {
        case .inner:
            0
        case .middle:
            .pi / 5
        case .outer:
            .pi / 9
        }
        let angle = 2 * .pi * Double(index) / Double(count) - .pi / 2 + offset
        let x = center.x + radius * CGFloat(cos(angle))
        let y = center.y + radius * CGFloat(sin(angle))
        return CGPoint(x: x, y: y)
    }

}

#Preview {
    OrbitMapView(viewModel: OrbitView.ViewModel())
}
