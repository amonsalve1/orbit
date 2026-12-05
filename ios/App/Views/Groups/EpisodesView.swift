//
//  EpisodesView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import SwiftUI

struct EpisodesView: View {

    // MARK: - Properties

    @State private var viewModel: ViewModel

    let name: String

    // MARK: - Constants

    private let emptyMessage = "no past weeks yet"

    // MARK: - Init

    init(group: FriendGroup) {
        _viewModel = State(initialValue: ViewModel(groupId: group.id))
        self.name = group.name
    }

    // MARK: - UI

    var body: some View {
        content
            .navigationTitle(name)
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.fetch()
            }
            .onDisappear {
                viewModel.player.stop()
            }
    }

    @ViewBuilder
    private var content: some View {
        if let episodes = viewModel.episodes {
            if episodes.isEmpty {
                EmptyStateView(symbol: "waveform", message: emptyMessage)
            } else {
                episodeList(episodes)
            }
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetch() }
            }
        } else {
            LoadingView()
        }
    }

    // MARK: - Supporting

    private func episodeList(_ episodes: [Episode]) -> some View {
        List(episodes) { episode in
            episodeRow(episode)
        }
        .refreshable {
            await viewModel.fetch()
        }
    }

    private func episodeRow(_ episode: Episode) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
                Text(episode.weekStart.shortDate)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)

                Text(episode.text)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)

                if viewModel.player.playing == episode, let speakerText = viewModel.player.speakerText {
                    Text(speakerText)
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.accent)
                }
            }

            Spacer()

            Button {
                viewModel.player.toggle(episode)
            } label: {
                Image(systemName: viewModel.player.playing == episode ? "stop.circle" : "play.circle")
                    .font(Constants.Fonts.headline)
            }
            .tint(Constants.Colors.accent)
            .buttonStyle(.borderless)
        }
    }

}

#Preview {
    NavigationStack {
        EpisodesView(group: FriendGroup(id: 1, members: [], name: "home crew", timezone: nil))
    }
}
