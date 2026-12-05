//
//  MoonView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct MoonView: View {

    // MARK: - Properties

    let item: CatalogItem
    let size: CGFloat
    var showsRim = true

    // MARK: - UI

    var body: some View {
        ZStack {
            if showsRim {
                Image("moon-rim")
                    .resizable()
                    .frame(width: size * Constants.Sizes.moonRimScale, height: size * Constants.Sizes.moonRimScale)
            }

            surface
                .frame(width: size, height: size)
                .clipShape(Circle())

            Image("moon-glint")
                .resizable()
                .frame(width: Constants.Sizes.moonGlint, height: Constants.Sizes.moonGlint)
                .offset(x: -size * 0.1, y: -size * 0.1)
        }
    }

    private var surface: some View {
        ZStack {
            Image(item.kind.orb)
                .resizable()

            AsyncImage(url: item.imageUrl?.mediaURL) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Color.clear
            }
        }
    }

}

#Preview {
    MoonView(
        item: CatalogItem(id: 101, imageUrl: nil, kind: .music, subtitle: "Frank Ocean", title: "Blonde"),
        size: 116
    )
    .padding()
    .background(Constants.Colors.background)
}
