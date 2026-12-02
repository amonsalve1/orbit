//
//  QuestionCard.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import SwiftUI

struct QuestionCard: View {

    // MARK: - Properties

    let question: Question
    let name: String
    let onAnswer: () -> Void

    // MARK: - Constants

    private let answerTitle = "answer"
    private let youTitle = "you"

    // MARK: - UI

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
            Text(question.text)
                .font(Constants.Fonts.headline)
                .foregroundStyle(Constants.Colors.textPrimary)

            answers
        }
        .padding(Constants.Padding.card)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Constants.Colors.secondaryBackground, in: RoundedRectangle(cornerRadius: Constants.Radius.card))
    }

    @ViewBuilder
    private var answers: some View {
        if let mine = question.mine {
            answerRow(youTitle, mine)

            if let theirs = question.theirs {
                answerRow(name, theirs)
            } else {
                Text("waiting for \(name)")
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }
        } else {
            Button(answerTitle, action: onAnswer)
                .font(Constants.Fonts.caption)
                .tint(Constants.Colors.accent)
                .buttonStyle(.bordered)
        }
    }

    // MARK: - Supporting

    private func answerRow(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
            Text(title)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)

            Text(text)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)
        }
    }

}

#Preview {
    QuestionCard(
        question: Question(id: 61, mine: "a speaker", text: "what would you bring to a desert island?", theirs: nil),
        name: "dani"
    ) {}
}
