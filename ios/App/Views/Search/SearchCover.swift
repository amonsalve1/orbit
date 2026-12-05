//
//  SearchCover.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SearchCover: View {

    // MARK: - Properties

    let item: CatalogItem
    let width: CGFloat
    var isLarge = false

    // MARK: - UI

    var body: some View {
        AsyncImage(url: isLarge ? item.imageUrl?.largeCoverURL : item.imageUrl?.mediaURL) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            placeholder
        }
        .frame(width: width, height: width / item.kind.coverAspect)
        .clipShape(RoundedRectangle(cornerRadius: isLarge ? Constants.Radius.card : Constants.Radius.tileDuration))
    }

    private var placeholder: some View {
        Rectangle()
            .fill(Constants.Colors.placeholder)
            .overlay(alignment: .bottomLeading) {
                if width >= Constants.Sizes.searchShelfCover {
                    Text(item.title.lowercased())
                        .font(isLarge ? Constants.Fonts.title : Constants.Fonts.capsuleCaption)
                        .foregroundStyle(Constants.Colors.textSecondary)
                        .lineLimit(2)
                        .padding(isLarge ? Constants.Padding.stackSpacing : Constants.Padding.planetLabel)
                }
            }
    }

}
