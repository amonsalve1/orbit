//
//  FriendsView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct FriendsView: View {

    // MARK: - Properties

    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let title = "friends"
    private let emptyMessage = "no friends in orbit yet"
    private let removeTitle = "remove"

    // MARK: - UI

    var body: some View {
        content
            .navigationTitle(title)
            .toolbar {
                addButton
            }
            .task {
                await viewModel.fetchFriends()
            }
            .sheet(item: $viewModel.sheet) { sheet in
                sheetContent(sheet)
            }
            .confirmationDialog(
                removeTitle,
                isPresented: $viewModel.isConfirmingRemoval,
                presenting: viewModel.friendToRemove
            ) { friend in
                Button("\(removeTitle) \(friend.name)", role: .destructive) {
                    Task { await viewModel.remove(friend) }
                }
            }
            .alert(viewModel.alertMessage ?? "", isPresented: $viewModel.isShowingAlert) {}
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.friends != nil {
            if viewModel.isEmpty {
                EmptyStateView(symbol: "person.2", message: emptyMessage)
            } else {
                friendList
            }
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetchFriends() }
            }
        } else {
            LoadingView()
        }
    }

    private var addButton: some View {
        Button {
            viewModel.sheet = .addFriend
        } label: {
            Image(systemName: "plus")
        }
        .tint(Constants.Colors.accent)
    }

    private var friendList: some View {
        List {
            requestSection
            friendSection("here now", friends: viewModel.hereNow)
            friendSection("everyone", friends: viewModel.everyone)
        }
        .refreshable {
            await viewModel.fetchFriends()
        }
    }

    @ViewBuilder
    private var requestSection: some View {
        if !viewModel.requests.isEmpty {
            Section("incoming") {
                ForEach(viewModel.requests) { request in
                    RequestRow(request: request) { accepted in
                        Task { await viewModel.answer(request, accepted: accepted) }
                    }
                }
            }
        }
    }

    // MARK: - Supporting

    @ViewBuilder
    private func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .addFriend:
            AddFriendSheet {
                Task { await viewModel.fetchFriends() }
            }
        case .checkIn(let friend):
            CheckInSheet(friendId: friend.id, name: friend.name) {
                Task { await viewModel.fetchFriends() }
            }
        }
    }

    @ViewBuilder
    private func friendSection(_ title: String, friends: [Friend]) -> some View {
        if !friends.isEmpty {
            Section(title) {
                ForEach(friends) { friend in
                    NavigationLink {
                        FriendPageView(friendId: friend.id)
                    } label: {
                        FriendRow(friend: friend) {
                            viewModel.sheet = .checkIn(friend)
                        }
                    }
                    .swipeActions {
                        Button(removeTitle, role: .destructive) {
                            viewModel.friendToRemove = friend
                        }
                        .tint(Constants.Colors.error)
                    }
                }
            }
        }
    }

}

#Preview {
    NavigationStack {
        FriendsView()
    }
}
