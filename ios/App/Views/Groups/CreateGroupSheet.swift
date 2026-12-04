//
//  CreateGroupSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import SwiftUI

struct CreateGroupSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ViewModel()

    let onCreate: () -> Void

    // MARK: - Constants

    private let title = "new group"
    private let namePrompt = "group name"
    private let friendsTitle = "who's in"
    private let createTitle = "create"
    private let cancelTitle = "cancel"

    // MARK: - UI

    var body: some View {
        NavigationStack {
            form
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        cancelButton
                    }

                    ToolbarItem(placement: .confirmationAction) {
                        createButton
                    }
                }
                .task {
                    await viewModel.fetchFriends()
                }
        }
    }

    private var form: some View {
        Form {
            TextField(namePrompt, text: $viewModel.name)
                .font(Constants.Fonts.body)

            Section(friendsTitle) {
                if let friends = viewModel.friends {
                    ForEach(friends) { friend in
                        friendRow(friend)
                    }
                } else {
                    ProgressView()
                }
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.error)
            }
        }
    }

    private var cancelButton: some View {
        Button(cancelTitle) {
            dismiss()
        }
        .tint(Constants.Colors.accent)
    }

    private var createButton: some View {
        Button(createTitle) {
            Task {
                if await viewModel.submit() {
                    onCreate()
                    dismiss()
                }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(!viewModel.canSubmit)
    }

    // MARK: - Supporting

    private func friendRow(_ friend: Friend) -> some View {
        Button {
            viewModel.toggle(friend)
        } label: {
            HStack {
                Text(friend.name)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)

                Spacer()

                if viewModel.selected.contains(friend) {
                    Image(systemName: "checkmark")
                        .foregroundStyle(Constants.Colors.accent)
                }
            }
        }
    }

}

#Preview {
    CreateGroupSheet {}
}
