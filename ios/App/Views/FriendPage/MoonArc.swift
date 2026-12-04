//
//  MoonArc.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct MoonArc: View {

    // MARK: - Properties

    let items: [ShelfItem]
    let onSelect: (ShelfItem) -> Void

    // MARK: - Constants

    private let title = "moon · you both"
    private let height: CGFloat = 150
    private let sideOffset: CGFloat = 138.5
    private let sideDrop: CGFloat = 42

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.cardSpacing) {
            Text(title)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.accent)

            ZStack(alignment: .top) {
                Image("shelf-arc")
                    .resizable()
                    .frame(width: Constants.Sizes.shelfArc, height: Constants.Sizes.shelfArc)
                    .offset(y: Constants.Sizes.moonHighlight / 2)

                moons
            }
            .frame(height: height, alignment: .top)
            .frame(maxWidth: .infinity)
            .clipped()
        }
    }

    private var moons: some View {
        ZStack(alignment: .top) {
            if let center = items.first {
                moon(center, size: Constants.Sizes.moonCenter, isHighlighted: true)
            }

            if items.count > 1 {
                moon(items[1], size: Constants.Sizes.moonSide, isHighlighted: false)
                    .offset(x: -sideOffset, y: sideDrop)
            }

            if items.count > 2 {
                moon(items[2], size: Constants.Sizes.moonSide, isHighlighted: false)
                    .offset(x: sideOffset, y: sideDrop)
            }
        }
    }

    // MARK: - Supporting

    private func moon(_ shelfItem: ShelfItem, size: CGFloat, isHighlighted: Bool) -> some View {
        Button {
            onSelect(shelfItem)
        } label: {
            VStack(spacing: Constants.Padding.cardSpacing) {
                ZStack {
                    if isHighlighted {
                        Image("moon-highlight")
                            .resizable()
                            .frame(width: Constants.Sizes.moonHighlight, height: Constants.Sizes.moonHighlight)
                    }

                    Image(shelfItem.item.kind.orb)
                        .resizable()
                        .frame(width: size, height: size)
                }

                VStack(spacing: Constants.Padding.planetLabel) {
                    Text(shelfItem.item.title)
                        .font(isHighlighted ? Constants.Fonts.body : Constants.Fonts.caption)
                        .lineLimit(1)

                    Text(shelfItem.item.kind.verb)
                        .font(Constants.Fonts.tabLabel)
                }
                .foregroundStyle(Constants.Colors.textPrimary)
                .frame(width: Constants.Sizes.moonLabel)
            }
        }
        .buttonStyle(.plain)
    }

}
