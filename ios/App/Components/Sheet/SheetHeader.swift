//
//  SheetHeader.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SheetHeader: View {

    // MARK: - Properties

    let title: String
    var name: String?

    // MARK: - UI

    var body: some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            if let name {
                GlassPlanet(text: name.initials, glow: .clear, size: Constants.Sizes.friendPlanet)
            }

            Text(title)
                .font(Constants.Fonts.headline)
                .foregroundStyle(Constants.Colors.textPrimary)
        }
    }

}
