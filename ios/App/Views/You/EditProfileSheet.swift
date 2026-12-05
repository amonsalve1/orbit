//
//  EditProfileSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import PhotosUI
import SwiftUI

struct EditProfileSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel
    @State private var photoItem: PhotosPickerItem?

    let onSave: () -> Void

    // MARK: - Constants

    private let title = "edit profile"
    private let saveTitle = "save"
    private let cancelTitle = "cancel"
    private let photoTitle = "change photo"
    private let uploadingTitle = "uploading…"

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
            photoSection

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

    private var photoSection: some View {
        Section {
            HStack(spacing: Constants.Padding.stackSpacing) {
                GlassPlanet(
                    text: viewModel.name.initials,
                    glow: .clear,
                    size: Constants.Sizes.pagePlanet,
                    photo: viewModel.avatarUrl
                )

                PhotosPicker(selection: $photoItem, matching: .images) {
                    Text(viewModel.isUploading ? uploadingTitle : photoTitle)
                        .foregroundStyle(Constants.Colors.accent)
                }
                .disabled(viewModel.isUploading)
            }
        }
        .onChange(of: photoItem) { _, item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self) else { return }
                if await viewModel.uploadPhoto(data) {
                    onSave()
                }
            }
        }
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
            avatarUrl: nil,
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
