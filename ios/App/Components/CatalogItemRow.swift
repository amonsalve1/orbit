//
//  CatalogItemRow.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import SwiftUI

struct CatalogItemRow: View {

    // MARK: - Properties

    let item: CatalogItem

    // MARK: - UI

    var body: some View {
        VStack(alignment: .leading) {
            Text(item.title)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)

            if let subtitle = item.subtitle {
                Text(subtitle)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }
        }
    }

}
