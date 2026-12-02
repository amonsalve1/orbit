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

    private let title = "question"
    private let prompt = "your answer"
    private let doneTitle = "done"
    private let cancelTitle = "cancel"

    // MARK: - Init

    init(question: Question, name: String, onAnswer: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(question: question))
        self.name = name
        self.onAnswer = onAnswer
    }

    // MARK: - UI

    var body: some View {
        NavigationStack {
            form
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        if viewModel.answered == nil {
                            cancelButton
                        }
                    }

                    ToolbarItem(placement: .confirmationAction) {
                        doneButton
                    }
                }
        }
    }

    @ViewBuilder
    private var form: some View {
        if let answered = viewModel.answered {
            QuestionCard(question: answered, name: name) {}
                .padding(.horizontal, Constants.Padding.screenHorizontal)
                .frame(maxHeight: .infinity, alignment: .top)
        } else {
            Form {
                Section(viewModel.question.text) {
                    TextField(prompt, text: $viewModel.text, axis: .vertical)
                        .font(Constants.Fonts.body)
                }

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.error)
                }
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
            if viewModel.answered != nil {
                onAnswer()
                dismiss()
            } else {
                Task { await viewModel.submit() }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(viewModel.answered == nil && !viewModel.canSubmit)
    }

}

#Preview {
    AnswerSheet(
        question: Question(id: 61, mine: nil, text: "what would you bring to a desert island?", theirs: nil),
        name: "dani"
    ) {}
}
