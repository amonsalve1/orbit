//
//  PlansView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct PlansView: View {

    // MARK: - Properties

    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let title = "plans"
    private let noOverlapsMessage = "no one overlaps with you yet"
    private let cancelTitle = "cancel plan"
    private let launchTitle = "launch windows"
    private let windowsTitle = "open windows"
    private let abortTitle = "abort"
    private let planTitle = "plan"

    // MARK: - UI

    var body: some View {
        content
            .navigationTitle(title)
            .task {
                await viewModel.fetch()
            }
            .confirmationDialog(
                cancelTitle,
                isPresented: $viewModel.isConfirmingCancel,
                presenting: viewModel.planToCancel
            ) { plan in
                Button("\(cancelTitle) \(plan.title)", role: .destructive) {
                    Task { await viewModel.cancel(plan) }
                }
            }
            .sheet(item: $viewModel.sheet) { sheet in
                sheetContent(sheet)
            }
            .alert(viewModel.alertMessage ?? "", isPresented: $viewModel.isShowingAlert) {}
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoaded {
            planList
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetch() }
            }
        } else {
            LoadingView()
        }
    }

    private var planList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.Padding.section + Constants.Padding.cardSpacing) {
                CountdownCard(
                    countdownText: viewModel.countdownText,
                    homeText: viewModel.homeText,
                    progress: viewModel.countdownProgress
                ) {
                    viewModel.sheet = .homeDates
                }

                launchSection
                windowsSection
            }
            .padding(.horizontal, Constants.Padding.stackSpacing)
        }
        .refreshable {
            await viewModel.fetch()
        }
    }

    private var launchSection: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
            SectionHeader(title: launchTitle)

            if viewModel.chartRows.isEmpty {
                Text(noOverlapsMessage)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textSecondary)
            } else {
                LaunchChart(
                    rows: viewModel.chartRows,
                    home: viewModel.homeSpan,
                    startText: viewModel.homeStartText,
                    endText: viewModel.homeEndText
                )
            }
        }
    }

    private var windowsSection: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
            SectionHeader(title: windowsTitle)

            ForEach(viewModel.plans ?? []) { plan in
                windowRow(name: plan.friend.name, title: plan.friend.name, detail: viewModel.planText(for: plan)) {
                    Button(abortTitle) {
                        viewModel.planToCancel = plan
                    }
                    .buttonStyle(CapsuleButtonStyle())
                }
            }

            ForEach(viewModel.overlaps ?? []) { overlap in
                windowRow(
                    name: overlap.friend.name,
                    title: viewModel.windowText(for: overlap),
                    detail: viewModel.rangeText(for: overlap)
                ) {
                    Button(planTitle) {
                        viewModel.sheet = .plan(overlap)
                    }
                    .buttonStyle(CapsuleButtonStyle(isFilled: true))
                }
            }
        }
    }

    // MARK: - Supporting

    @ViewBuilder
    private func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .homeDates:
            HomeDatesSheet { homeDate in
                Task { await viewModel.saveHomeDate(homeDate) }
            }
        case .plan(let overlap):
            PlanSheet(friendId: overlap.friend.id, name: overlap.friend.name, start: overlap.start, end: overlap.end) {
                Task { await viewModel.fetch() }
            }
        }
    }

    private func windowRow(
        name: String,
        title: String,
        detail: String,
        @ViewBuilder action: () -> some View
    ) -> some View {
        HStack(spacing: Constants.Padding.screenHorizontal) {
            GlassPlanet(text: name.initials, glow: Constants.Colors.moodGood, size: Constants.Sizes.friendPlanet)

            VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
                Text(title)
                    .font(Constants.Fonts.body)

                Text(detail)
                    .font(Constants.Fonts.caption)
            }
            .foregroundStyle(Constants.Colors.textPrimary)

            Spacer()

            action()
        }
    }

}

#Preview {
    NavigationStack {
        PlansView()
    }
}
