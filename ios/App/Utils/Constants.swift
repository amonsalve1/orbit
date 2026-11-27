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

        static let screenHorizontal: CGFloat = 16
        static let screenTop: CGFloat = 48
        static let stackSpacing: CGFloat = 12

    }

    // MARK: - Sizes

    enum Sizes {

        static let moodDot: CGFloat = 10

    }

}
