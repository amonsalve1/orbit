//
//  AddFriendSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import SwiftUI

struct AddFriendSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ViewModel()

    let onAdd: () -> Void

    // MARK: - Constants

    private let title = "add a friend"
    private let addTitle = "add"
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
                        addButton
                    }
                }
        }
    }

    private var form: some View {
        Form {
            TextField("username", text: $viewModel.username)
                .font(Constants.Fonts.body)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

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

    private var addButton: some View {
        Button(addTitle) {
            Task {
                if await viewModel.submit() {
                    onAdd()
                    dismiss()
                }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(!viewModel.canSubmit)
    }

}

#Preview {
    AddFriendSheet {}
}
