//
//  VerdictSheetViewModel.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import Foundation
import Observation

extension VerdictSheet {

    @Observable
    final class ViewModel {

        // MARK: - Properties

        var verdict = ""
        var unlockedSend: Send?
        var errorMessage: String?
        var isSubmitting = false

        let send: Send

        private let api: APIService

        // MARK: - Init

        init(send: Send, api: APIService = API.service) {
            self.send = send
            self.api = api
        }

        // MARK: - Computed Properties

        var canSubmit: Bool {
            !trimmedVerdict.isEmpty && !isSubmitting && unlockedSend == nil
        }

        private var trimmedVerdict: String {
            verdict.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // MARK: - Requests

        func submit() async -> Bool {
            isSubmitting = true
            errorMessage = nil
            defer { isSubmitting = false }

            do {
                unlockedSend = try await api.setVerdict(sendId: send.id, verdict: trimmedVerdict)
                return true
            } catch {
                errorMessage = error.localizedDescription
                return false
            }
        }

    }

}
