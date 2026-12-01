//
//  ShelfItemCard.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import SwiftUI

struct ShelfItemCard: View {

    // MARK: - Properties

    let shelfItem: ShelfItem

    // MARK: - Constants

    private let youBothTitle = "you both"

    // MARK: - UI

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
            Image(systemName: shelfItem.item.kind.symbol)
                .foregroundStyle(Constants.Colors.textSecondary)

            titleText
            subtitleText

            Spacer(minLength: 0)

            youBothTag
        }
        .padding(Constants.Padding.card)
        .frame(width: Constants.Sizes.shelfCard, height: Constants.Sizes.shelfCard, alignment: .topLeading)
        .background(Constants.Colors.secondaryBackground, in: RoundedRectangle(cornerRadius: Constants.Radius.card))
    }

    private var titleText: some View {
        Text(shelfItem.item.title)
            .font(Constants.Fonts.headline)
            .foregroundStyle(Constants.Colors.textPrimary)
            .lineLimit(2)
            .multilineTextAlignment(.leading)
    }

    @ViewBuilder
    private var subtitleText: some View {
        if let subtitle = shelfItem.item.subtitle {
            Text(subtitle)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
                .lineLimit(1)
        }
    }

    @ViewBuilder
    private var youBothTag: some View {
        if shelfItem.youBoth == true {
            Text(youBothTitle)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.accent)
        }
    }

}

#Preview {
    ShelfItemCard(
        shelfItem: ShelfItem(
            id: 31,
            item: CatalogItem(id: 101, imageUrl: nil, kind: .music, subtitle: "Frank Ocean", title: "Blonde"),
            shelf: "lately",
            timestamp: .now,
            youBoth: true
        )
    )
}
