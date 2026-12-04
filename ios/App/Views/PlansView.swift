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
    private let editTitle = "edit"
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
        List {
            homeSection
            overlapSection
            plannedSection
        }
        .refreshable {
            await viewModel.fetch()
        }
    }

    private var homeSection: some View {
        Section("you're home") {
            HStack {
                Text(viewModel.homeText)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)

                Spacer()

                Button(editTitle) {
                    viewModel.sheet = .homeDates
                }
                .font(Constants.Fonts.caption)
                .tint(Constants.Colors.accent)
                .buttonStyle(.borderless)
            }
        }
    }

    private var overlapSection: some View {
        Section("while you overlap") {
            if let overlaps = viewModel.overlaps, !overlaps.isEmpty {
                ForEach(overlaps) { overlap in
                    overlapRow(overlap)
                }
            } else {
                Text(noOverlapsMessage)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }
        }
    }

    @ViewBuilder
    private var plannedSection: some View {
        if let plans = viewModel.plans, !plans.isEmpty {
            Section("planned") {
                ForEach(plans) { plan in
                    planRow(plan)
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

    private func overlapRow(_ overlap: OverlapEntry) -> some View {
        VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
            HStack {
                Text(overlap.friend.name)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)

                Spacer()

                Text(viewModel.rangeText(for: overlap))
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)

                Button(planTitle) {
                    viewModel.sheet = .plan(overlap)
                }
                .font(Constants.Fonts.caption)
                .tint(Constants.Colors.accent)
                .buttonStyle(.borderless)
            }

            Rectangle()
                .fill(Constants.Colors.accent)
                .frame(height: Constants.Sizes.overlapBar)
                .containerRelativeFrame(.horizontal, alignment: .leading) { width, _ in
                    width * viewModel.barFraction(for: overlap) * Constants.Sizes.overlapBarScale
                }
        }
    }

    private func planRow(_ plan: Plan) -> some View {
        HStack {
            Text(viewModel.dateText(for: plan))
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)

            Text(plan.title)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)

            Spacer()

            Button {
                viewModel.planToCancel = plan
            } label: {
                Image(systemName: "xmark")
            }
            .tint(Constants.Colors.textSecondary)
            .buttonStyle(.borderless)
        }
    }

}

#Preview {
    NavigationStack {
        PlansView()
    }
}
