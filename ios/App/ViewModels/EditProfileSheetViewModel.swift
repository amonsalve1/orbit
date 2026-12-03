//
//  EditProfileSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation
import Observation

extension EditProfileSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var name: String
        var college: String
        var city: String
        var timezone: String
        var errorMessage: String?
        var isSubmitting = false

        let timezones = TimeZone.knownTimeZoneIdentifiers

        private let api: APIService

        // MARK: - Init

        init(user: User, api: APIService = API.service) {
            self.name = user.name
            self.college = user.college ?? ""
            self.city = user.city ?? ""
            self.timezone = user.timezone ?? TimeZone.current.identifier
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            !trimmed(name).isEmpty && !isSubmitting
        }

        // MARK: - Requests

        func submit() async -> Bool {
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                _ = try await api.updateProfile(
                    name: trimmed(name),
                    college: trimmed(college),
                    city: trimmed(city),
                    timezone: timezone
                )
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

        // MARK: - Helpers

        private func trimmed(_ text: String) -> String {
            text.trimmingCharacters(in: .whitespaces)
        }

    }

}
