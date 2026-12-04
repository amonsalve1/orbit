//
//  CapsuleTile.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct CapsuleTile: View {

    // MARK: - Properties

    let item: CatalogItem?
    let action: () -> Void

    // MARK: - Constants

    private let sourceTitle = "Atmosphere"
    private let detailsTitle = "details"

    // MARK: - UI

    var body: some View {
        Button(action: action) {
            VStack(spacing: Constants.Padding.screenHorizontal) {
                VStack(spacing: Constants.Padding.cardSpacing + 2) {
                    Text(sourceTitle)
                        .font(Constants.Fonts.body)
                        .underline()
                        .foregroundStyle(Constants.Colors.textPrimary)

                    tile
                }

                Text(item?.title ?? detailsTitle)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textSecondary)
                    .lineLimit(1)
                    .padding(.horizontal, Constants.Padding.screenHorizontal - 1)
                    .padding(.vertical, Constants.Padding.cardSpacing + 2)
                    .frame(width: Constants.Sizes.capsuleTileButton)
                    .background(Constants.Colors.field, in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(Constants.Colors.fieldStroke)
                    }
                    .shadow(color: Constants.Colors.highlight.opacity(item == nil ? 0.42 : 0), radius: 13.5)
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    private var tile: some View {
        RoundedRectangle(cornerRadius: Constants.Radius.field)
            .fill(Constants.Colors.field)
            .overlay {
                if let item {
                    AsyncImage(url: item.imageUrl?.mediaURL) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Image(item.kind.orb)
                            .resizable()
                            .frame(width: Constants.Sizes.moonCenter, height: Constants.Sizes.moonCenter)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Constants.Radius.field))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.Radius.field)
                    .stroke(Constants.Colors.fieldStroke)
            }
            .frame(width: Constants.Sizes.capsuleTile, height: Constants.Sizes.capsuleTile)
            .shadow(color: Constants.Colors.highlight.opacity(item == nil ? 0.42 : 0), radius: 27)
    }

}
