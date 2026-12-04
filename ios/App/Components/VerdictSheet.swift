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
    private let sendTitle = "open capsule"
    private let doneTitle = "done"

    // MARK: - Init

    init(send: Send, onVerdict: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(send: send))
        self.onVerdict = onVerdict
    }

    // MARK: - UI

    var body: some View {
        OrbitSheet(spacing: Constants.Padding.screenHorizontal) {
            SheetSection(label: title) {
                SheetQuote(text: viewModel.send.item.title)
            }

            if let unlocked = viewModel.unlockedSend {
                SheetMessage(name: viewModel.send.sender.name, text: unlocked.note ?? "")
            } else {
                SheetField(label: "", prompt: prompt, text: $viewModel.verdict, isMultiline: true)
            }

            errorText

            Spacer(minLength: 0)

            button
        }
    }

    @ViewBuilder
    private var errorText: some View {
        if let errorMessage = viewModel.errorMessage {
            Text(errorMessage)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.error)
        }
    }

    private var button: some View {
        let isOpen = viewModel.unlockedSend != nil

        return GlowButton(
            title: isOpen ? doneTitle : sendTitle,
            isEnabled: isOpen || viewModel.canSubmit,
            isFilled: isOpen || viewModel.canSubmit
        ) {
            if isOpen {
                onVerdict()
                dismiss()
            } else {
                Task { _ = await viewModel.submit() }
            }
        }
    }

}

#Preview {
    VerdictSheet(
        send: Send(
            id: 51,
            item: CatalogItem(id: 104, imageUrl: nil, kind: .game, subtitle: "Supergiant Games", title: "Hades"),
            locked: true,
            note: nil,
            receiver: UserSummary(avatarUrl: nil, id: 1, name: "ana monsalve", username: "ana"),
            sender: UserSummary(avatarUrl: nil, id: 2, name: "dani okafor", username: "dani"),
            timestamp: .now,
            verdict: nil
        )
    ) {}
}
