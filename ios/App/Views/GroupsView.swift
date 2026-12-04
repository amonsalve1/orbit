//
//  GroupsView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct GroupsView: View {

    // MARK: - Properties

    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let title = "groups"
    private let emptyMessage = "start a group with your friends"
    private let noPromptMessage = "no prompt this week yet"
    private let answerTitle = "answer"
    private let answeredTitle = "you're in"
    private let pastWeeksTitle = "past weeks"

    // MARK: - UI

    var body: some View {
        content
            .navigationTitle(title)
            .toolbar {
                addButton
            }
            .task {
                await viewModel.fetch()
            }
            .sheet(item: $viewModel.sheet) { sheet in
                sheetContent(sheet)
            }
    }

    @ViewBuilder
    private var content: some View {
        if let groups = viewModel.groups {
            if groups.isEmpty {
                EmptyStateView(symbol: "person.3", message: emptyMessage)
            } else {
                groupList(groups)
            }
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetch() }
            }
        } else {
            LoadingView()
        }
    }

    private var addButton: some View {
        Button {
            viewModel.sheet = .createGroup
        } label: {
            Image(systemName: "plus")
        }
        .tint(Constants.Colors.accent)
    }

    // MARK: - Supporting

    private func groupList(_ groups: [FriendGroup]) -> some View {
        List(groups) { group in
            Section(group.name) {
                promptRow(group)

                NavigationLink(pastWeeksTitle) {
                    EpisodesView(group: group)
                }
                .font(Constants.Fonts.body)
            }
        }
        .refreshable {
            await viewModel.fetch()
        }
    }

    @ViewBuilder
    private func promptRow(_ group: FriendGroup) -> some View {
        if let prompt = viewModel.prompts[group.id] {
            VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
                Text("this week: \(prompt.text)")
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)

                HStack {
                    Text(viewModel.countText(for: group))
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.textSecondary)

                    Spacer()

                    answerButton(prompt)
                }

                if viewModel.hasAnswered(prompt) {
                    Text(viewModel.answeredText(for: prompt))
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.textSecondary)
                }
            }
        } else {
            Text(noPromptMessage)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textSecondary)
        }
    }

    @ViewBuilder
    private func answerButton(_ prompt: Prompt) -> some View {
        if viewModel.hasAnswered(prompt) {
            Text(answeredTitle)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.accent)
        } else {
            Button(answerTitle) {
                viewModel.sheet = .answer(prompt)
            }
            .font(Constants.Fonts.caption)
            .tint(Constants.Colors.accent)
            .buttonStyle(.bordered)
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .answer(let prompt):
            PromptAnswerSheet(prompt: prompt) {
                Task { await viewModel.fetch() }
            }
        case .createGroup:
            CreateGroupSheet {
                Task { await viewModel.fetch() }
            }
        }
    }

}

#Preview {
    NavigationStack {
        GroupsView()
    }
}
