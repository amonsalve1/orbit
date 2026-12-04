//
//  PromptAnswerSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import Observation
import PhotosUI
import SwiftUI

extension PromptAnswerSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var photoItem: PhotosPickerItem?
        var photo: UIImage?
        var errorMessage: String?
        var isSubmitting = false

        let prompt: Prompt
        let recorder = AudioRecorder()

        private let api: APIService
        private let photoQuality = 0.8

        // MARK: - Init

        init(prompt: Prompt, api: APIService = API.service) {
            self.prompt = prompt
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            (photo != nil || recorder.recording != nil) && !recorder.isRecording && !isSubmitting
        }

        var durationText: String {
            let seconds = Int(recorder.duration.rounded())
            return String(format: "%02d:%02d", seconds / 60, seconds % 60)
        }

        // MARK: - Requests

        func loadPhoto() async {
            guard let data = try? await photoItem?.loadTransferable(type: Data.self) else { return }
            photo = UIImage(data: data)
        }

        func toggleRecording() async {
            if recorder.isRecording {
                recorder.stop()
            } else if await !recorder.start() {
                errorMessage = "turn on the microphone in settings to record"
            }
        }

        func submit() async -> Bool {
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                _ = try await api.answerPrompt(
                    promptId: prompt.id,
                    photo: photo?.jpegData(compressionQuality: photoQuality),
                    audio: recorder.recording
                )
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

    }

}
