//
//  CountdownCard.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct CountdownCard: View {

    // MARK: - Properties

    let countdownText: String
    let homeText: String
    let progress: Double
    let onEdit: () -> Void

    // MARK: - Constants

    private let title = "RE-ENTRY COUNTDOWN"
    private let editTitle = "edit dates"
    private let height: CGFloat = 174
    private let arcTop: CGFloat = 106
    private let planetInset: CGFloat = 25
    private let planetY: CGFloat = 142

    // MARK: - UI

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width

            ZStack(alignment: .topLeading) {
                arc(width: width)
                endPlanet
                    .position(x: planetInset, y: planetY)
                endPlanet
                    .position(x: width - planetInset, y: planetY)
                traveler
                    .position(travelerPosition(width: width))
                heading
                editButton
                    .position(x: width - Constants.Sizes.editButtonCenter, y: Constants.Padding.section + 6)
                homeLabel
                    .position(x: width / 2, y: height - Constants.Padding.section + 2)
            }
        }
        .frame(height: height)
        .clipped()
        .glassCard()
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
            Text(title)
                .font(Constants.Fonts.caption)
                .fontWeight(.medium)

            Text(countdownText)
                .font(Constants.Fonts.countdown)
                .tracking(5.7)
        }
        .foregroundStyle(Constants.Colors.textPrimary)
        .padding(.leading, Constants.Padding.section - 5)
        .padding(.top, Constants.Padding.screenHorizontal - 1)
    }

    private var editButton: some View {
        Button(editTitle, action: onEdit)
            .font(Constants.Fonts.tabLabel)
            .foregroundStyle(Constants.Colors.textPrimary)
            .padding(.horizontal, Constants.Padding.pillHorizontal)
            .padding(.vertical, Constants.Padding.pillVertical + 2)
            .background(Constants.Colors.textOnHighlight, in: Capsule())
            .overlay {
                Capsule()
                    .stroke(Constants.Colors.fieldStroke)
            }
    }

    private var endPlanet: some View {
        ZStack {
            Image("countdown-planet")
                .resizable()
                .frame(width: Constants.Sizes.countdownPlanet, height: Constants.Sizes.countdownPlanet)

            Image("countdown-ring")
                .resizable()
                .frame(width: Constants.Sizes.countdownRing, height: Constants.Sizes.countdownRing)
                .shadow(color: Constants.Colors.textOnHighlight, radius: 4)
        }
    }

    private var traveler: some View {
        Image("countdown-dot")
            .resizable()
            .frame(width: Constants.Sizes.countdownRing, height: Constants.Sizes.countdownRing)
            .shadow(color: Constants.Colors.highlight.opacity(0.6), radius: 4)
    }

    private var homeLabel: some View {
        Text(homeText)
            .font(Constants.Fonts.tabLabel)
            .foregroundStyle(Constants.Colors.textPrimary)
    }

    // MARK: - Supporting

    private func arc(width: CGFloat) -> some View {
        Image("countdown-arc")
            .resizable()
            .frame(width: Constants.Sizes.countdownArc, height: Constants.Sizes.countdownArc)
            .position(x: width / 2, y: arcTop + Constants.Sizes.countdownArc / 2)
    }

    private func travelerPosition(width: CGFloat) -> CGPoint {
        let radius = Constants.Sizes.countdownArc / 2
        let centerX = width / 2
        let x = planetInset + (width - planetInset * 2) * progress
        let dx = x - centerX
        let y = arcTop + radius - (radius * radius - dx * dx).squareRoot()
        return CGPoint(x: x, y: y)
    }

}
