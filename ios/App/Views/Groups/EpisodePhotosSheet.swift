//
//  EpisodePhotosSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct EpisodePhotosSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss

    let episode: Episode

    // MARK: - Constants

    private let doneTitle = "done"
    private let emptyMessage = "no photos this week"
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 18), count: 3)

    // MARK: - UI

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(episode.text)
                .navigationBarTitleDisplayMode(.inline)
                .screenBackground()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(doneTitle) {
                            dismiss()
                        }
                    }
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        let photos = episode.clips.compactMap { clip in clip.photoUrl.map { (clip.user, $0) } }

        if photos.isEmpty {
            EmptyStateView(symbol: "photo", message: emptyMessage)
        } else {
            ScrollView {
                LazyVGrid(columns: columns, spacing: Constants.Padding.screenHorizontal) {
                    ForEach(photos, id: \.1) { user, url in
                        photo(user: user, url: url)
                    }
                }
                .padding(Constants.Padding.screenHorizontal)
            }
        }
    }

    // MARK: - Supporting

    private func photo(user: UserSummary, url: String) -> some View {
        RoundedRectangle(cornerRadius: Constants.Radius.tile)
            .fill(Constants.Colors.textMuted)
            .overlay {
                AsyncImage(url: url.mediaURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Text(user.username)
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.textPrimary)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Constants.Radius.tile))
            .frame(height: Constants.Sizes.tileHeight)
    }

}
