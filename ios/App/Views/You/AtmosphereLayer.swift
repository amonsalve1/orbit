//
//  AtmosphereLayer.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct AtmosphereLayer: View {

    // MARK: - Properties

    @State private var centeredId: Int?

    let kind: CatalogKind
    let items: [ShelfItem]
    let onRemove: (ShelfItem) -> Void

    // MARK: - Constants

    private let removeTitle = "remove"
    private let arcOffset: CGFloat = 18
    private let titleInset: CGFloat = 52
    private let titleTop: CGFloat = 11

    // MARK: - UI

    var body: some View {
        ZStack(alignment: .topLeading) {
            GeometryReader { proxy in
                Image(kind.layerArc)
                    .resizable()
                    .frame(width: Constants.Sizes.layerArc, height: Constants.Sizes.layerArc)
                    .position(x: proxy.size.width / 2, y: arcOffset + Constants.Sizes.carouselMoon + Constants.Sizes.layerArc / 2)
            }

            Text(kind.layerTitle)
                .font(Constants.Fonts.caption)
                .foregroundStyle(kind.layerColor)
                .position(x: titleInset, y: titleTop)

            GeometryReader { proxy in
                carousel(inset: max(0, (proxy.size.width - Constants.Sizes.carouselItem) / 2))
            }
            .padding(.top, arcOffset)
        }
        .frame(height: Constants.Sizes.carouselHeight)
        .clipped()
    }

    private func carousel(inset: CGFloat) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(alignment: .top, spacing: 0) {
                ForEach(items) { shelfItem in
                    moon(shelfItem)
                        .id(shelfItem.id)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, inset, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $centeredId, anchor: .center)
        .mask {
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .black, location: 0.2),
                    .init(color: .black, location: 0.8),
                    .init(color: .clear, location: 1)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
        .sensoryFeedback(.selection, trigger: centeredId)
        .onAppear {
            if centeredId == nil, !items.isEmpty {
                centeredId = items[items.count / 2].id
            }
        }
    }

    // MARK: - Supporting

    private func moon(_ shelfItem: ShelfItem) -> some View {
        Button {
            withAnimation(Constants.Motion.select) {
                centeredId = shelfItem.id
            }
        } label: {
            VStack(spacing: Constants.Padding.stackSpacing) {
                MoonView(item: shelfItem.item, size: Constants.Sizes.carouselMoon, showsRim: false)
                    .visualEffect { content, proxy in
                        content
                            .scaleEffect(Constants.Motion.carouselMinScale + Constants.Motion.carouselScaleRange * emphasis(proxy))
                    }
                    .frame(height: Constants.Sizes.carouselMoon * Constants.Motion.carouselMaxScale)

                label(shelfItem)
                    .visualEffect { content, proxy in
                        content
                            .opacity(Constants.Motion.carouselMinOpacity + (1 - Constants.Motion.carouselMinOpacity) * emphasis(proxy))
                            .offset(y: Constants.Motion.carouselLabelDrop * emphasis(proxy))
                    }
            }
            .frame(width: Constants.Sizes.carouselItem)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                onRemove(shelfItem)
            } label: {
                Text(removeTitle)
            }
        }
    }

    private func label(_ shelfItem: ShelfItem) -> some View {
        VStack(spacing: Constants.Stroke.card * 2) {
            Text(shelfItem.item.title)
                .font(Constants.Fonts.body)

            if let subtitle = shelfItem.item.subtitle {
                Text(subtitle)
                    .font(Constants.Fonts.tabLabel)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }
        }
        .foregroundStyle(Constants.Colors.textPrimary)
        .multilineTextAlignment(.center)
        .lineLimit(2)
    }

    private nonisolated func emphasis(_ proxy: GeometryProxy) -> CGFloat {
        let frame = proxy.frame(in: .scrollView)
        let viewport = proxy.bounds(of: .scrollView)?.width ?? frame.width
        let distance = abs(frame.midX - viewport / 2)
        let closeness = max(0, 1 - distance / Constants.Sizes.carouselFalloff)
        return closeness * closeness * (3 - 2 * closeness)
    }

}

#Preview {
    AtmosphereLayer(
        kind: .music,
        items: [
            ShelfItem(
                id: 1,
                item: CatalogItem(id: 101, imageUrl: nil, kind: .music, subtitle: "Frank Ocean", title: "Blonde"),
                shelf: "lately",
                timestamp: .now,
                youBoth: nil
            ),
            ShelfItem(
                id: 2,
                item: CatalogItem(id: 102, imageUrl: nil, kind: .music, subtitle: "SZA", title: "Low"),
                shelf: "lately",
                timestamp: .now,
                youBoth: nil
            )
        ]
    ) { _ in }
    .background(Constants.Colors.background)
}
