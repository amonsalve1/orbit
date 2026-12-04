//
//  AtmosphereLayer.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct AtmosphereLayer: View {

    // MARK: - Properties

    let kind: CatalogKind
    let items: [ShelfItem]
    let onRemove: (ShelfItem) -> Void

    // MARK: - Constants

    private let width: CGFloat = 393
    private let height: CGFloat = 88
    private let sideSize: CGFloat = 30
    private let centerSize: CGFloat = 35
    private let moreSize: CGFloat = 24

    // MARK: - UI

    var body: some View {
        ZStack(alignment: .topLeading) {
            Image(kind.layerArc)
                .resizable()
                .frame(width: Constants.Sizes.layerArc, height: Constants.Sizes.layerArc)
                .position(x: width / 2 - 5, y: 18 + Constants.Sizes.layerArc / 2)

            Text(kind.layerTitle)
                .font(Constants.Fonts.caption)
                .foregroundStyle(kind.layerColor)
                .position(x: 52, y: 11)

            if items.count > 1 {
                moon(items[1], size: sideSize, isCenter: false)
                    .position(x: 118, y: 8 + sideSize / 2)
            }

            if let center = items.first {
                moon(center, size: centerSize, isCenter: true)
                    .position(x: 198.5, y: centerSize / 2)
            }

            if items.count > 2 {
                moon(items[2], size: sideSize, isCenter: false)
                    .position(x: 279, y: 8 + sideSize / 2)
            }

            if items.count > 3 {
                more(items.count - 3)
                    .position(x: 354, y: 27 + moreSize / 2)
            }
        }
        .frame(width: width, height: height, alignment: .topLeading)
        .frame(maxWidth: .infinity)
        .clipped()
    }

    // MARK: - Supporting

    private func moon(_ shelfItem: ShelfItem, size: CGFloat, isCenter: Bool) -> some View {
        MoonView(item: shelfItem.item, size: size, showsRim: false)
            .overlay(alignment: .top) {
                VStack(spacing: Constants.Stroke.card * 2) {
                    Text(shelfItem.item.title)
                        .font(isCenter ? Constants.Fonts.caption : Constants.Fonts.tabLabel)

                    if isCenter, let subtitle = shelfItem.item.subtitle {
                        Text(subtitle)
                            .font(Constants.Fonts.tabLabel)
                    }
                }
                .foregroundStyle(Constants.Colors.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: Constants.Sizes.moonLabel - 21)
                .offset(y: size + (isCenter ? 4 : 4))
                .fixedSize(horizontal: false, vertical: true)
            }
            .contextMenu {
                Button(role: .destructive) {
                    onRemove(shelfItem)
                } label: {
                    Text("remove")
                }
            }
    }

    private func more(_ count: Int) -> some View {
        Image(kind.orb)
            .resizable()
            .frame(width: moreSize, height: moreSize)
            .overlay {
                Text("+\(count)")
                    .font(Constants.Fonts.tabLabel)
                    .foregroundStyle(Constants.Colors.textPrimary)
            }
    }

}
