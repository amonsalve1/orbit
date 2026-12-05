//
//  AnswerSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import SwiftUI

struct AnswerSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel

    let name: String
    let onAnswer: () -> Void

    // MARK: - Constants

    private let title = "pair question"
    private let prompt = "type in your response"
    private let hiddenText = "their answer unlocks when you answer yours"
    private let sendTitle = "send"
    private let doneTitle = "done"

    // MARK: - Init

    init(question: Question, name: String, onAnswer: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(question: question))
        self.name = name
        self.onAnswer = onAnswer
    }

    // MARK: - UI

    var body: some View {
        OrbitSheet(spacing: Constants.Padding.screenHorizontal) {
            SheetSection(label: title) {
                SheetQuote(text: viewModel.question.text)
            }

            answers
            errorText

            Spacer(minLength: 0)

            if viewModel.answered == nil {
                SheetField(label: "", prompt: prompt, text: $viewModel.text, isMultiline: true)
            }

            button
        }
    }

    @ViewBuilder
    private var answers: some View {
        if let answered = viewModel.answered {
            SheetMessage(name: name, text: answered.theirs ?? "waiting for \(name)")

            if let mine = answered.mine {
                SheetMessage(name: viewModel.myName, text: mine)
            }
        } else {
            SheetMessage(name: name, text: hiddenText, isHidden: true)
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
        let isAnswered = viewModel.answered != nil

        return GlowButton(
            title: isAnswered ? doneTitle : sendTitle,
            isEnabled: isAnswered || viewModel.canSubmit,
            isFilled: isAnswered || viewModel.canSubmit
        ) {
            if isAnswered {
                onAnswer()
                dismiss()
            } else {
                Task { await viewModel.submit() }
            }
        }
    }

}

#Preview {
    AnswerSheet(
        question: Question(id: 61, mine: nil, text: "what would you bring to a desert island?", theirs: nil),
        name: "dani"
    ) {}
}
