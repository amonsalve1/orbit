//
//  Constants.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

enum Constants {

    // MARK: - Colors

    enum Colors {

        static let accent = Color.blue
        static let background = Color(uiColor: .systemBackground)
        static let error = Color.red
        static let secondaryBackground = Color(uiColor: .secondarySystemBackground)
        static let textPrimary = Color.primary
        static let textSecondary = Color.secondary

        static let moodGood = Color.green
        static let moodOkay = Color.yellow
        static let moodQuiet = Color.gray
        static let moodRough = Color.orange
        static let moodUnknown = Color(uiColor: .systemGray4)
        static let ringLine = Color(uiColor: .systemGray5)

    }

    // MARK: - Fonts

    enum Fonts {

        static let title = Font.system(.title, weight: .bold)
        static let headline = Font.system(.headline)
        static let body = Font.system(.body)
        static let caption = Font.system(.caption)
        static let stateIcon = Font.system(size: 40)

    }

    // MARK: - Padding

    enum Padding {

        static let card: CGFloat = 12
        static let cardSpacing: CGFloat = 6
        static let pillHorizontal: CGFloat = 10
        static let pillVertical: CGFloat = 6
        static let planetLabel: CGFloat = 4
        static let screenHorizontal: CGFloat = 16
        static let screenTop: CGFloat = 48
        static let section: CGFloat = 24
        static let stackSpacing: CGFloat = 12

    }

    // MARK: - Sizes

    enum Sizes {

        static let kindIcon: CGFloat = 28
        static let moodDot: CGFloat = 10
        static let newDot: CGFloat = 10
        static let overlapBar: CGFloat = 6
        static let overlapBarScale: CGFloat = 0.8
        static let pagePlanet: CGFloat = 88
        static let planet: CGFloat = 40
        static let shelfCard: CGFloat = 140
        static let you: CGFloat = 52

    }

    // MARK: - Radius

    enum Radius {

        static let card: CGFloat = 12

    }

    // MARK: - Opacity

    enum Opacity {

        static let outerRing: Double = 0.4

    }

}
