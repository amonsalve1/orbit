//
//  EpisodesViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation
import Observation

extension EpisodesView {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var episodes: [Episode]?
        var errorMessage: String?
        let player = ClipPlayer()

        private let groupId: Int
        private let api: APIService

        // MARK: - Init

        init(groupId: Int, api: APIService = API.service) {
            self.groupId = groupId
            self.api = api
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

    }

}
