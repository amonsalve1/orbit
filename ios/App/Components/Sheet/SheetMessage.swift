//
//  SheetMessage.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SheetMessage: View {

    // MARK: - Properties

    let name: String
    let text: String
    var isHidden = false

    // MARK: - UI

    var body: some View {
        HStack(spacing: Constants.Padding.screenHorizontal) {
            GlassPlanet(text: name.initials, glow: .clear, size: Constants.Sizes.messageAvatar)

            Text(text)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)
                .blur(radius: isHidden ? Constants.Sizes.lockedBlur / 2 : 0)
        }
    }

}
