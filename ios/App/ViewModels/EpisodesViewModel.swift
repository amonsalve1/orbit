//
//  EpisodesViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import AVFoundation
import Foundation
import Observation

extension EpisodesView {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var episodes: [Episode]?
        var errorMessage: String?
        var playing: Episode?
        var clipIndex = 0

        private let groupId: Int
        private let api: APIService
        private let player = AVPlayer()
        private var endObserver: NSObjectProtocol?

        // MARK: - Init

        init(groupId: Int, api: APIService = API.service) {
            self.groupId = groupId
            self.api = api
        }

        // MARK: - Computed Properties

        var speakerText: String? {
            guard let playing, playing.clips.indices.contains(clipIndex) else { return nil }
            return "\(playing.clips[clipIndex].user.name) is speaking"
        }

        // MARK: - Requests

        func fetch() async {
            if episodes == nil {
                errorMessage = nil
            }

            do {
                episodes = try await api.fetchEpisodes(groupId: groupId).episodes
            } catch where !error.isCancellation {
                errorMessage = error.localizedDescription
            } catch {}
        }

        // MARK: - Playback

        func toggle(_ episode: Episode) {
            if playing == episode {
                stop()
            } else {
                playing = episode
                play(at: 0)
            }
        }

        func stop() {
            player.pause()
            playing = nil
            clipIndex = 0
            removeObserver()
        }

        private func play(at index: Int) {
            guard let playing, playing.clips.indices.contains(index),
                  let url = playing.clips[index].audioUrl.mediaURL else {
                stop()
                return
            }

            clipIndex = index
            let item = AVPlayerItem(url: url)
            removeObserver()
            endObserver = NotificationCenter.default.addObserver(
                forName: AVPlayerItem.didPlayToEndTimeNotification,
                object: item,
                queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.play(at: index + 1)
                }
            }
            player.replaceCurrentItem(with: item)
            player.play()
        }

        private func removeObserver() {
            if let endObserver {
                NotificationCenter.default.removeObserver(endObserver)
            }
            endObserver = nil
        }

    }

}
