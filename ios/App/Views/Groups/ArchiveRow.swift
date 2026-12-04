//
//  ArchiveRow.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct ArchiveRow: View {

    // MARK: - Properties

    let title: String
    let speakerText: String?
    let isPlaying: Bool
    let onPhotos: () -> Void
    let onVoice: () -> Void

    // MARK: - UI

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
                Text(title)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)

                if isPlaying, let speakerText {
                    Text(speakerText)
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.accent)
                }
            }

            Spacer()

            HStack(spacing: Constants.Padding.archiveIcons) {
                iconButton("archive-photo", action: onPhotos)
                iconButton("archive-voice", action: onVoice)
                    .opacity(isPlaying ? 0.5 : 1)
            }
        }
        .padding(.horizontal, Constants.Padding.section - Constants.Padding.planetLabel)
        .padding(.vertical, Constants.Padding.screenHorizontal)
        .glassCard()
    }

    // MARK: - Supporting

    private func iconButton(_ name: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(name)
                .resizable()
                .frame(width: Constants.Sizes.archiveIcon, height: Constants.Sizes.archiveIcon)
        }
        .buttonStyle(.plain)
    }

}
