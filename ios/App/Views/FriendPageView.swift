//
//  FriendPageView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import SwiftUI

struct FriendPageView: View {

    // MARK: - Properties

    @State private var viewModel: ViewModel

    // MARK: - Constants

    private let latelyTitle = "lately"
    private let logTitle = "log"
    private let planTitle = "plan"
    private let sendTitle = "send"
    private let sentTitle = "sent to you"
    private let questionTitle = "question"

    // MARK: - Init

    init(friendId: Int) {
        _viewModel = State(initialValue: ViewModel(friendId: friendId))
    }

    // MARK: - UI

    var body: some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.page != nil {
                    sendButton
                }
            }
            .task {
                await viewModel.fetchPage()
            }
            .sheet(item: $viewModel.sheet) { sheet in
                sheetContent(sheet)
            }
    }

    @ViewBuilder
    private var content: some View {
        if let page = viewModel.page {
            pageContent(page)
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetchPage() }
            }
        } else {
            LoadingView()
        }
    }

    private var sendButton: some View {
        Button(sendTitle) {
            viewModel.sheet = .send
        }
        .tint(Constants.Colors.accent)
    }

    // MARK: - Supporting

    private func pageContent(_ page: FriendPage) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.Padding.section) {
                header(page)
                readouts
                lately(page.shelf)
                sentToYou
                question(page.question)
                history
            }
            .padding(.horizontal, Constants.Padding.screenHorizontal)
        }
        .refreshable {
            await viewModel.fetchPage()
        }
    }

    private func header(_ page: FriendPage) -> some View {
        VStack(spacing: Constants.Padding.cardSpacing) {
            Circle()
                .fill(page.mood?.color ?? Constants.Colors.moodUnknown)
                .frame(width: Constants.Sizes.pagePlanet, height: Constants.Sizes.pagePlanet)

            Text(page.name)
                .font(Constants.Fonts.title)
                .foregroundStyle(Constants.Colors.textPrimary)

            Text(viewModel.detailText)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    private var readouts: some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            readout(viewModel.signalText)

            Button(logTitle) {
                viewModel.sheet = .checkIn
            }
            .font(Constants.Fonts.caption)
            .tint(Constants.Colors.accent)

            if let overlap = viewModel.page?.overlap, let overlapText = viewModel.overlapText {
                readout(overlapText)

                Button(planTitle) {
                    viewModel.sheet = .plan(overlap)
                }
                .font(Constants.Fonts.caption)
                .tint(Constants.Colors.accent)
            }
        }
    }

    private func readout(_ text: String) -> some View {
        Text(text)
            .font(Constants.Fonts.caption)
            .foregroundStyle(Constants.Colors.textPrimary)
            .padding(.horizontal, Constants.Padding.pillHorizontal)
            .padding(.vertical, Constants.Padding.pillVertical)
            .background(Constants.Colors.secondaryBackground, in: Capsule())
    }

    @ViewBuilder
    private func lately(_ shelf: [ShelfItem]) -> some View {
        if !shelf.isEmpty {
            VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
                sectionTitle(latelyTitle)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Constants.Padding.stackSpacing) {
                        ForEach(shelf) { shelfItem in
                            Button {
                                viewModel.sheet = .reply(shelfItem)
                            } label: {
                                ShelfItemCard(shelfItem: shelfItem)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var sentToYou: some View {
        if !viewModel.sentToYou.isEmpty {
            VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
                sectionTitle(sentTitle)

                ForEach(viewModel.sentToYou) { send in
                    SendRow(send: send) {
                        viewModel.sheet = .verdict(send)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func question(_ question: Question?) -> some View {
        if let question {
            VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
                sectionTitle(questionTitle)

                QuestionCard(question: question, name: viewModel.firstName) {
                    viewModel.sheet = .answer(question)
                }
            }
        }
    }

    @ViewBuilder
    private var history: some View {
        if !viewModel.moons.isEmpty {
            VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
                sectionTitle("you and \(viewModel.firstName)")

                ForEach(viewModel.moons, id: \.self) { moon in
                    moonRow(moon)
                }
            }
        }
    }

    private func moonRow(_ moon: Moon) -> some View {
        HStack {
            Text(moon.kind)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)

            Text(moon.title)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)

            Spacer()

            Text(viewModel.dateText(for: moon))
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .checkIn:
            CheckInSheet(friendId: viewModel.page?.id ?? 0, name: viewModel.firstName) {
                Task { await viewModel.fetchPage() }
            }
        case .plan(let overlap):
            PlanSheet(
                friendId: viewModel.page?.id ?? 0,
                name: viewModel.firstName,
                start: overlap.start,
                end: overlap.end
            ) {
                Task { await viewModel.fetchPage() }
            }
        case .reply(let shelfItem):
            ReplySheet(shelfItem: shelfItem) {
                Task { await viewModel.fetchPage() }
            }
        case .send:
            SendSheet(receiverId: viewModel.page?.id ?? 0, name: viewModel.firstName) {
                Task { await viewModel.fetchPage() }
            }
        case .answer(let question):
            AnswerSheet(question: question, name: viewModel.firstName) {
                Task { await viewModel.fetchPage() }
            }
        case .verdict(let send):
            VerdictSheet(send: send) {
                Task { await viewModel.fetchPage() }
            }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(Constants.Fonts.headline)
            .foregroundStyle(Constants.Colors.textPrimary)
    }

}

#Preview {
    NavigationStack {
        FriendPageView(friendId: 2)
    }
}
