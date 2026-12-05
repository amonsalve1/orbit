//
//  EditProfileSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Foundation
import UIKit
import Observation

extension EditProfileSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var name: String
        var college: String
        var city: String
        var timezone: String
        var avatarUrl: String?
        var errorMessage: String?
        var isSubmitting = false
        var isUploading = false

        let timezones = TimeZone.knownTimeZoneIdentifiers

        private let api: APIService
        private let maxPhotoSide: CGFloat = 1024
        private let photoQuality: CGFloat = 0.8

        // MARK: - Init

        init(user: User, api: APIService = API.service) {
            self.name = user.name
            self.college = user.college ?? ""
            self.city = user.city ?? ""
            self.timezone = user.timezone ?? TimeZone.current.identifier
            self.avatarUrl = user.avatarUrl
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

        func uploadPhoto(_ data: Data) async -> Bool {
            guard let jpeg = resizedJPEG(data) else { return false }
            isUploading = true
            errorMessage = nil
            defer { isUploading = false }

            do {
                avatarUrl = try await api.uploadPhoto(jpeg).avatarUrl
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

        // MARK: - Helpers

        private func resizedJPEG(_ data: Data) -> Data? {
            guard let image = UIImage(data: data) else { return nil }
            let scale = min(1, maxPhotoSide / max(image.size.width, image.size.height))
            let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
            let resized = UIGraphicsImageRenderer(size: size).image { _ in
                image.draw(in: CGRect(origin: .zero, size: size))
            }
            return resized.jpegData(compressionQuality: photoQuality)
        }

        private func trimmed(_ text: String) -> String {
            text.trimmingCharacters(in: .whitespaces)
        }

    }

}
