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

    private let flight: Flight?

    // MARK: - Constants

    private let onlineTitle = "ONLINE NOW"
    private let sentTitle = "sent to you"

    // MARK: - Init

    init(friendId: Int) {
        _viewModel = State(initialValue: ViewModel(friendId: friendId))
        flight = nil
    }

    init(viewModel: ViewModel, flight: Flight) {
        _viewModel = State(initialValue: viewModel)
        self.flight = flight
    }

    // MARK: - UI

    var body: some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .scrollContentBackground(.hidden)
            .background {
                if flight == nil {
                    Constants.Colors.background
                        .ignoresSafeArea()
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
        if let name = viewModel.name {
            pageContent(name)
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetchPage() }
            }
        } else {
            LoadingView()
        }
    }

    // MARK: - Supporting

    private func pageContent(_ name: String) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.Padding.section) {
                header(name)
                    .cameraFade(isPageVisible)

                stage(name)

                Group {
                    failure
                    moonArc
                    questionBar(viewModel.page?.question)
                    sentToYou
                    history
                }
                .cameraFade(isPageVisible)
            }
            .padding(.horizontal, Constants.Padding.screenHorizontal)
            .motion(Constants.Motion.reveal, value: viewModel.page)
        }
        .refreshable {
            await viewModel.fetchPage()
        }
    }

    private var isPageVisible: Bool {
        flight?.isPageVisible != false
    }

    private func header(_ name: String) -> some View {
        VStack(spacing: Constants.Padding.planetLabel) {
            Text(name)
                .font(Constants.Fonts.display)
                .foregroundStyle(Constants.Colors.textPrimary)

            HStack(spacing: Constants.Padding.cardSpacing) {
                if let moodText = viewModel.moodText {
                    Circle()
                        .fill(viewModel.mood?.color ?? Constants.Colors.moodUnknown)
                        .frame(width: Constants.Sizes.moodDot, height: Constants.Sizes.moodDot)

                    Text("\(moodText) ·")
                }

                Text(viewModel.placeText)
            }
            .font(Constants.Fonts.caption)
            .foregroundStyle(Constants.Colors.textPrimary)

            if viewModel.hereNow {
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

    private func stage(_ name: String) -> some View {
        FriendStage(
            name: name,
            mood: viewModel.heroMood,
            avatarUrl: viewModel.avatarUrl,
            flipLabel: viewModel.flipLabel,
            isFlipped: viewModel.isFlipped,
            isActive: viewModel.page != nil && flight?.isLanded != false,
            flight: flight,
            sendText: viewModel.sendText,
            signalText: viewModel.signalText,
            launchTitle: viewModel.launchTitle,
            overlapText: viewModel.overlapText,
            moonItems: viewModel.arcItems.prefix(4).map(\.item)
        ) {
            viewModel.isFlipped.toggle()
        } onSend: {
            viewModel.sheet = .send
        } onLog: {
            viewModel.sheet = .checkIn
        } onPlan: {
            if let overlap = viewModel.page?.overlap {
                viewModel.sheet = .plan(overlap)
            }
        }
        .padding(.horizontal, -Constants.Padding.screenHorizontal)
    }

    @ViewBuilder
    private var failure: some View {
        if viewModel.page == nil, let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetchPage() }
            }
        }
    }

    @ViewBuilder
    private var moonArc: some View {
        if !viewModel.arcItems.isEmpty {
            MoonArc(items: viewModel.arcItems) { shelfItem in
                viewModel.sheet = .reply(shelfItem)
            }
            .padding(.horizontal, -Constants.Padding.screenHorizontal)
        }
    }

    @ViewBuilder
    private func questionBar(_ question: Question?) -> some View {
        if let question {
            PairQuestionBar(text: viewModel.questionText) {
                if question.mine == nil {
                    viewModel.sheet = .answer(question)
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
            ReplySheet(shelfItem: shelfItem, name: viewModel.firstName) {
                Task { await viewModel.fetchPage() }
            }
        case .send:
            SearchSheet(mode: .send(receiverId: viewModel.receiverId, name: viewModel.firstName)) {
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
