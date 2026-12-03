//
//  AddShelfSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import SwiftUI

struct AddShelfSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ViewModel()

    let onAdd: () -> Void

    // MARK: - Constants

    private let title = "add to shelf"
    private let shelfTitle = "shelf"
    private let addTitle = "add"
    private let cancelTitle = "cancel"

    // MARK: - UI

    var body: some View {
        NavigationStack {
            content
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

    @ViewBuilder
    private var content: some View {
        if let item = viewModel.selectedItem {
            shelfForm(item)
        } else {
            CatalogSearchList { item in
                viewModel.selectedItem = item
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

    // MARK: - Supporting

    private func shelfForm(_ item: CatalogItem) -> some View {
        Form {
            Section {
                Button {
                    viewModel.selectedItem = nil
                } label: {
                    CatalogItemRow(item: item)
                }
            }

            Picker(shelfTitle, selection: $viewModel.shelf) {
                ForEach(viewModel.shelves, id: \.self) { shelf in
                    Text(shelf)
                        .tag(shelf)
                }
            }
            .font(Constants.Fonts.body)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.error)
            }
        }
    }

}

#Preview {
    AddShelfSheet {}
}
