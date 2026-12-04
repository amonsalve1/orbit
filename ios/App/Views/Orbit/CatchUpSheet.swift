//
//  CatchUpSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import SwiftUI

struct CatchUpSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let title = "catch up"
    private let doneTitle = "done"
    private let emptyMessage = "you're all caught up"

    // MARK: - UI

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        doneButton
                    }
                }
                .navigationDestination(item: $viewModel.selectedPerson) { person in
                    FriendPageView(friendId: person.id)
                }
                .task {
                    await viewModel.fetch()
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if let entries = viewModel.entries {
            if entries.isEmpty {
                EmptyStateView(symbol: "checkmark.circle", message: emptyMessage)
            } else {
                entryList(entries)
            }
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetch() }
            }
        } else {
            LoadingView()
        }
    }

    private var doneButton: some View {
        Button(doneTitle) {
            dismiss()
        }
        .tint(Constants.Colors.accent)
    }

    // MARK: - Supporting

    private func entryList(_ entries: [FeedEntry]) -> some View {
        List(entries) { entry in
            Button {
                viewModel.selectedPerson = viewModel.person(for: entry)
            } label: {
                entryRow(entry)
            }
        }
        .refreshable {
            await viewModel.fetch()
        }
    }

    private func entryRow(_ entry: FeedEntry) -> some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
                Text(viewModel.text(for: entry))
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)

                if let detail = viewModel.detailText(for: entry) {
                    Text(detail)
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.textSecondary)
                }
            }

            Spacer()

            Text(viewModel.dateText(for: entry))
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
        }
    }

}

#Preview {
    CatchUpSheet()
}
