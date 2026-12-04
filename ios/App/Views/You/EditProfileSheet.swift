//
//  EditProfileSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import SwiftUI

struct EditProfileSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel

    let onSave: () -> Void

    // MARK: - Constants

    private let title = "edit profile"
    private let saveTitle = "save"
    private let cancelTitle = "cancel"

    // MARK: - Init

    init(user: User, onSave: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(user: user))
        self.onSave = onSave
    }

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
                        saveButton
                    }
                }
        }
    }

    private var form: some View {
        Form {
            Section {
                TextField("name", text: $viewModel.name)
                TextField("college", text: $viewModel.college)
                TextField("city", text: $viewModel.city)
            }

            Picker("timezone", selection: $viewModel.timezone) {
                ForEach(viewModel.timezones, id: \.self) { identifier in
                    Text(identifier)
                        .tag(identifier)
                }
            }
            .pickerStyle(.navigationLink)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.error)
            }
        }
        .font(Constants.Fonts.body)
        .textInputAutocapitalization(.never)
    }

    private var cancelButton: some View {
        Button(cancelTitle) {
            dismiss()
        }
        .tint(Constants.Colors.accent)
    }

    private var saveButton: some View {
        Button(saveTitle) {
            Task {
                if await viewModel.submit() {
                    onSave()
                    dismiss()
                }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(!viewModel.canSubmit)
    }

}

#Preview {
    EditProfileSheet(
        user: User(
            city: "ithaca",
            college: "cornell",
            id: 1,
            mood: .happy,
            name: "ana monsalve",
            timezone: "America/New_York",
            username: "ana"
        )
    ) {}
}
