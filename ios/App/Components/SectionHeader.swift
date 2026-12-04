//
//  SectionHeader.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SectionHeader: View {

    // MARK: - Properties

    let title: String

    // MARK: - UI

    var body: some View {
        Text(title.uppercased())
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

}
