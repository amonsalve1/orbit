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
    @Namespace private var selection

    // MARK: - Constants

    private let title = "groups"
    private let emptyMessage = "start a group with your friends"
    private let newTitle = "+ new"
    private let searchPrompt = "search"
    private let lockedMessage = "answer to see others' responses"
    private let emptyArchiveMessage = "no past weeks yet"
    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: Constants.Padding.section - Constants.Padding.cardSpacing),
        count: 3
    )

    // MARK: - UI

    var body: some View {
        content
            .navigationTitle(title)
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

    // MARK: - Supporting

    private func groupList(_ groups: [FriendGroup]) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing + 2) {
                chips(groups)
                prompt
                tabs
                tabContent
            }
            .padding(.horizontal, Constants.Padding.stackSpacing)
        }
        .refreshable {
            await viewModel.fetch()
        }
    }

    private func chips(_ groups: [FriendGroup]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Constants.Padding.cardSpacing + 2) {
                ForEach(groups) { group in
                    GroupChip(
                        title: group.name,
                        isSelected: group.id == viewModel.selectedGroup?.id,
                        namespace: selection
                    ) {
                        withAnimation(Constants.Motion.select) {
                            viewModel.selectedGroupId = group.id
                        }
                    }
                }

                GroupChip(title: newTitle, isSelected: false, showsIcon: false) {
                    viewModel.sheet = .createGroup
                }
            }
            .padding(.vertical, Constants.Stroke.card)
        }
    }

    private var prompt: some View {
        PromptCard(
            text: viewModel.promptText,
            hasAnswered: viewModel.hasAnsweredSelected,
            action: promptAction
        )
    }

    private var promptAction: (() -> Void)? {
        guard let prompt = viewModel.selectedPrompt else { return nil }

        if viewModel.hasAnsweredSelected {
            guard let group = viewModel.selectedGroup else { return nil }
            return { viewModel.sheet = .recap(group) }
        }
        return { viewModel.sheet = .answer(prompt) }
    }

    private var tabs: some View {
        HStack(spacing: Constants.Padding.section - Constants.Padding.planetLabel) {
            ForEach(Tab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(Constants.Motion.select) {
                        viewModel.tab = tab
                    }
                } label: {
                    VStack(spacing: Constants.Padding.planetLabel) {
                        Text(tab.title)
                            .font(Constants.Fonts.body)
                            .foregroundStyle(Constants.Colors.textPrimary)

                        ZStack {
                            if viewModel.tab == tab {
                                Rectangle()
                                    .fill(Constants.Colors.highlight)
                                    .matchedGeometryEffect(id: Constants.Motion.tabUnderline, in: selection)
                            }
                        }
                        .frame(height: Constants.Stroke.card * 2)
                    }
                    .fixedSize()
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, Constants.Padding.section - Constants.Padding.planetLabel)
        .padding(.horizontal, Constants.Padding.planetLabel)
    }

    @ViewBuilder
    private var tabContent: some View {
        switch viewModel.tab {
        case .search:
            searchContent
        case .archive:
            archiveContent
        }
    }

    private var archiveContent: some View {
        VStack(spacing: Constants.Padding.cardSpacing + 2) {
            if viewModel.selectedEpisodes.isEmpty {
                Text(emptyArchiveMessage)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }

            ForEach(viewModel.selectedEpisodes) { episode in
                ArchiveRow(
                    title: viewModel.weekText(for: episode),
                    speakerText: viewModel.player.speakerText,
                    isPlaying: viewModel.player.playing == episode
                ) {
                    viewModel.sheet = .photos(episode)
                } onVoice: {
                    viewModel.player.toggle(episode)
                }
            }
        }
        .padding(.top, Constants.Padding.cardSpacing)
        .task(id: viewModel.selectedGroup?.id) {
            await viewModel.fetchEpisodes()
        }
    }

    private var searchContent: some View {
        VStack(spacing: Constants.Padding.screenHorizontal) {
            if viewModel.hasAnsweredSelected {
                SearchField(prompt: searchPrompt, text: $viewModel.query)
            } else {
                Text(lockedMessage)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(Constants.Padding.screenHorizontal)
                    .overlay {
                        RoundedRectangle(cornerRadius: Constants.Radius.field)
                            .stroke(Constants.Colors.fieldStroke, lineWidth: Constants.Stroke.hairline)
                    }
            }

            LazyVGrid(columns: columns, spacing: Constants.Padding.screenHorizontal) {
                ForEach(viewModel.visibleAnswers) { answer in
                    AnswerTile(answer: answer)
                }
            }
            .blur(radius: viewModel.hasAnsweredSelected ? 0 : Constants.Sizes.lockedBlur)
            .allowsHitTesting(viewModel.hasAnsweredSelected)
        }
        .padding(.horizontal, Constants.Padding.planetLabel)
        .padding(.top, Constants.Padding.cardSpacing)
    }

    @ViewBuilder
    private func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .answer(let prompt):
            PromptAnswerSheet(prompt: prompt, groupName: viewModel.selectedGroup?.name ?? "") {
                Task { await viewModel.fetch() }
            }
        case .createGroup:
            CreateGroupSheet {
                Task { await viewModel.fetch() }
            }
        case .photos(let episode):
            EpisodePhotosSheet(episode: episode)
        case .recap(let group):
            NavigationStack {
                EpisodesView(group: group)
                    .screenBackground()
            }
        }
    }

}

#Preview {
    NavigationStack {
        GroupsView()
    }
}
