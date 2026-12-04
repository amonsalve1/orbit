//
//  AnswerTile.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import AVFoundation
import SwiftUI

struct AnswerTile: View {

    // MARK: - Properties

    let answer: Answer

    @State private var duration: String?

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.cardSpacing + 2) {
            photo
            durationBox
        }
        .task {
            await loadDuration()
        }
    }

    private var photo: some View {
        RoundedRectangle(cornerRadius: Constants.Radius.tile)
            .fill(Constants.Colors.textMuted)
            .overlay {
                AsyncImage(url: answer.photoUrl?.mediaURL) { image in
                    image
                        .resizable()
                        .scaledToFill()
                } placeholder: {
                    Text(answer.user.username)
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.textPrimary)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Constants.Radius.tile))
            .frame(height: Constants.Sizes.tileHeight)
    }

    private var durationBox: some View {
        Text(duration ?? (answer.audioUrl == nil ? "photo" : "--:--"))
            .font(Constants.Fonts.tabLabel)
            .foregroundStyle(Constants.Colors.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: Constants.Sizes.tileDuration)
            .overlay {
                RoundedRectangle(cornerRadius: Constants.Radius.tileDuration)
                    .stroke(Constants.Colors.fieldStroke)
            }
    }

    // MARK: - Supporting

    private func loadDuration() async {
        guard let url = answer.audioUrl?.mediaURL,
              let time = try? await AVURLAsset(url: url).load(.duration) else { return }
        let seconds = Int(time.seconds.rounded())
        duration = String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

}
