//
//  MoodPickerSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import Foundation
import Observation

extension MoodPickerSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var selected: Mood

        let moods = Mood.allCases

        // MARK: - Init

        init(mood: Mood?) {
            selected = mood ?? Mood.fallback
        }

        // MARK: - Computed Properties

        var title: String {
            "feeling \(selected.title)"
        }

    }

}
