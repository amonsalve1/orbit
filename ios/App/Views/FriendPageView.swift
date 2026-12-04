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
    private let onlineTitle = "ONLINE NOW"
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
            .screenBackground()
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

    // MARK: - Supporting

    private func pageContent(_ page: FriendPage) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.Padding.section) {
                header(page)
                stage(page)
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
        VStack(spacing: Constants.Padding.planetLabel) {
            Text(page.name)
                .font(Constants.Fonts.display)
                .foregroundStyle(Constants.Colors.textPrimary)

            HStack(spacing: Constants.Padding.cardSpacing) {
                if let moodText = viewModel.moodText {
                    Circle()
                        .fill(page.mood?.color ?? Constants.Colors.moodUnknown)
                        .frame(width: Constants.Sizes.moodDot, height: Constants.Sizes.moodDot)

                    Text("\(moodText) ·")
                }

                Text(viewModel.placeText)
            }
            .font(Constants.Fonts.caption)
            .foregroundStyle(Constants.Colors.textPrimary)

            if page.hereNow {
                HStack(spacing: Constants.Padding.cardSpacing) {
                    LiveDot()

                    Text(onlineTitle)
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.accent)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func stage(_ page: FriendPage) -> some View {
        FriendStage(
            page: page,
            sendText: viewModel.sendText,
            signalText: viewModel.signalText,
            launchTitle: viewModel.launchTitle,
            overlapText: viewModel.overlapText
        ) {
            viewModel.sheet = .send
        } onLog: {
            viewModel.sheet = .checkIn
        } onPlan: {
            if let overlap = page.overlap {
                viewModel.sheet = .plan(overlap)
            }
        }
        .padding(.horizontal, -Constants.Padding.screenHorizontal)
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
