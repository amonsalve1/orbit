//
//  SheetSection.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SheetSection<Content: View>: View {

    // MARK: - Properties

    let label: String
    let content: Content

    // MARK: - Init

    init(label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    // MARK: - UI

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
            if !label.isEmpty {
                Text(label.uppercased())
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }

            content
        }
    }

}
