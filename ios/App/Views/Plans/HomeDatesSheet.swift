//
//  HomeDatesSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/1/26.
//

import SwiftUI

struct HomeDatesSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ViewModel()

    let onSave: (HomeDate) -> Void

    // MARK: - Constants

    private let title = "you're home"
    private let saveTitle = "save"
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
                        saveButton
                    }
                }
        }
    }

    private var form: some View {
        Form {
            DatePicker("from", selection: $viewModel.start, displayedComponents: .date)
            DatePicker("to", selection: $viewModel.end, in: viewModel.start..., displayedComponents: .date)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.error)
            }
        }
        .font(Constants.Fonts.body)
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
                if let homeDate = await viewModel.submit() {
                    onSave(homeDate)
                    dismiss()
                }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(!viewModel.canSubmit)
    }

}

#Preview {
    HomeDatesSheet { _ in }
}
