//
//  VerdictSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import SwiftUI

struct VerdictSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel

    let onVerdict: () -> Void

    // MARK: - Constants

    private let title = "tried it"
    private let prompt = "what did you think?"
    private let doneTitle = "done"
    private let cancelTitle = "cancel"

    // MARK: - Init

    init(send: Send, onVerdict: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(send: send))
        self.onVerdict = onVerdict
    }

    // MARK: - UI

    var body: some View {
        NavigationStack {
            form
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        if viewModel.unlockedSend == nil {
                            cancelButton
                        }
                    }

                    ToolbarItem(placement: .confirmationAction) {
                        doneButton
                    }
                }
        }
    }

    private var form: some View {
        Form {
            Section(viewModel.send.item.title) {
                TextField(prompt, text: $viewModel.verdict, axis: .vertical)
                    .font(Constants.Fonts.body)
                    .disabled(viewModel.unlockedSend != nil)
            }

            if let note = viewModel.unlockedSend?.note {
                Section("\(viewModel.send.sender.name) said") {
                    Text(note)
                        .font(Constants.Fonts.body)
                        .foregroundStyle(Constants.Colors.textPrimary)
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.error)
            }
        }
    }

    private var cancelButton: some View {
        Button(cancelTitle) {
            dismiss()
        }
        .tint(Constants.Colors.accent)
    }

    private var doneButton: some View {
        Button(doneTitle) {
            if viewModel.unlockedSend != nil {
                onVerdict()
                dismiss()
            } else {
                Task { await viewModel.submit() }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(viewModel.unlockedSend == nil && !viewModel.canSubmit)
    }

}

#Preview {
    VerdictSheet(
        send: Send(
            id: 51,
            item: CatalogItem(id: 104, imageUrl: nil, kind: .game, subtitle: "Supergiant Games", title: "Hades"),
            locked: true,
            note: nil,
            receiver: UserSummary(id: 1, name: "ana monsalve", username: "ana"),
            sender: UserSummary(id: 2, name: "dani okafor", username: "dani"),
            timestamp: .now,
            verdict: nil
        )
    ) {}
}
