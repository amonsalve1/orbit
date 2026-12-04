//
//  YouView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct YouView: View {

    // MARK: - Properties

    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let title = "profile"
    private let logOutTitle = "log out"
    private let editTitle = "edit"
    private let removeTitle = "remove"
    private let sentTitle = "sent to you"
    private let shelfTitle = "your shelf"
    private let emptyShelfMessage = "nothing on your shelf yet"

    // MARK: - UI

    var body: some View {
        content
            .navigationTitle(title)
            .toolbar {
                logOutButton
            }
            .task {
                await viewModel.fetch()
            }
            .sheet(item: $viewModel.sheet) { sheet in
                sheetContent(sheet)
            }
            .alert(viewModel.alertMessage ?? "", isPresented: $viewModel.isShowingAlert) {}
    }

    @ViewBuilder
    private var content: some View {
        if let me = viewModel.me {
            meList(me)
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetch() }
            }
        } else {
            LoadingView()
        }
    }

    private var logOutButton: some View {
        Button(logOutTitle, action: viewModel.logOut)
            .font(Constants.Fonts.body)
            .tint(Constants.Colors.accent)
    }

    // MARK: - Supporting

    private func meList(_ me: MeResponse) -> some View {
        List {
            header(me.user)
            sends(me.sends)
            shelf(me.shelf)
        }
        .refreshable {
            await viewModel.fetch()
        }
    }

    private func header(_ user: User) -> some View {
        Section {
            VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
                HStack {
                    Text(user.name)
                        .font(Constants.Fonts.title)
                        .foregroundStyle(Constants.Colors.textPrimary)

                    Spacer()

                    Button(editTitle) {
                        viewModel.sheet = .editProfile(user)
                    }
                    .font(Constants.Fonts.caption)
                    .tint(Constants.Colors.accent)
                    .buttonStyle(.borderless)
                }

                Text(viewModel.detailText)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)

                moodPicker
            }
        }
    }

    private var moodPicker: some View {
        HStack(spacing: Constants.Padding.cardSpacing) {
            ForEach(Mood.allCases, id: \.self) { mood in
                moodButton(mood)
            }
        }
        .padding(.top, Constants.Padding.cardSpacing)
    }

    private func moodButton(_ mood: Mood) -> some View {
        let isSelected = viewModel.mood == mood

        return Button {
            Task { await viewModel.setMood(mood) }
        } label: {
            HStack(spacing: Constants.Padding.planetLabel) {
                Circle()
                    .fill(mood.color)
                    .frame(width: Constants.Sizes.moodDot, height: Constants.Sizes.moodDot)

                Text(mood.rawValue)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textPrimary)
            }
            .padding(.horizontal, Constants.Padding.pillHorizontal)
            .padding(.vertical, Constants.Padding.pillVertical)
            .background(
                isSelected ? Constants.Colors.secondaryBackground : Constants.Colors.background,
                in: Capsule()
            )
        }
        .buttonStyle(.borderless)
    }

    @ViewBuilder
    private func sends(_ sends: [Send]) -> some View {
        if !sends.isEmpty {
            Section(sentTitle) {
                ForEach(sends) { send in
                    SendRow(send: send) {
                        viewModel.sheet = .verdict(send)
                    }
                    .listRowInsets(EdgeInsets())
                }
            }
        }
    }

    private func shelf(_ shelf: [ShelfItem]) -> some View {
        Section {
            if shelf.isEmpty {
                Text(emptyShelfMessage)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }

            ForEach(shelf) { shelfItem in
                shelfRow(shelfItem)
            }
        } header: {
            shelfHeader
        }
    }

    private var shelfHeader: some View {
        HStack {
            Text(shelfTitle)

            Spacer()

            Button {
                viewModel.sheet = .addItem
            } label: {
                Image(systemName: "plus")
            }
            .tint(Constants.Colors.accent)
        }
    }

    private func shelfRow(_ shelfItem: ShelfItem) -> some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            Image(systemName: shelfItem.item.kind.symbol)
                .foregroundStyle(Constants.Colors.textSecondary)
                .frame(width: Constants.Sizes.kindIcon)

            CatalogItemRow(item: shelfItem.item)

            Spacer()

            Text(shelfItem.shelf)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
        }
        .swipeActions {
            Button(removeTitle, role: .destructive) {
                Task { await viewModel.remove(shelfItem) }
            }
            .tint(Constants.Colors.error)
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .addItem:
            AddShelfSheet {
                Task { await viewModel.fetch() }
            }
        case .editProfile(let user):
            EditProfileSheet(user: user) {
                Task { await viewModel.fetch() }
            }
        case .verdict(let send):
            VerdictSheet(send: send) {
                Task { await viewModel.fetch() }
            }
        }
    }

}

#Preview {
    NavigationStack {
        YouView()
    }
}
