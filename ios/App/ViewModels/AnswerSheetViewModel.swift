//
//  AnswerSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import Foundation
import Observation

extension AnswerSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var text = ""
        var answered: Question?
        var errorMessage: String?
        var isSubmitting = false

        let question: Question

        private let api: APIService

        // MARK: - Init

        var myName: String {
            SessionStore.shared.session?.user.name ?? "you"
        }

        init(question: Question, api: APIService = API.service) {
            self.question = question
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            !trimmedText.isEmpty && !isSubmitting && answered == nil
        }

        private var trimmedText: String {
            text.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // MARK: - Requests

        func submit() async {
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                answered = try await api.answerQuestion(id: question.id, text: trimmedText)
            } catch {
                errorMessage = error.localizedDescription
            }
        }

    }

}
