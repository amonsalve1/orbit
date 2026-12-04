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

    private let layerTitle = "atmosphere layer"
    private let detailsTitle = "details"
    private let prompt = "Type to add..."
    private let doneTitle = "done"

    // MARK: - UI

    var body: some View {
        OrbitSheet {
            SheetSection(label: layerTitle) {
                FlowLayout(spacing: Constants.Padding.cardSpacing + 2) {
                    ForEach(viewModel.kinds, id: \.self) { kind in
                        SheetChip(title: kind.layerTitle, isSelected: viewModel.search.kind == kind) {
                            viewModel.selectKind(kind)
                        }
                    }
                }
            }

            SheetSection(label: detailsTitle) {
                details
            }

            errorText

            Spacer(minLength: 0)

            GlowButton(title: doneTitle, isEnabled: viewModel.canSubmit, isFilled: viewModel.canSubmit) {
                Task {
                    if await viewModel.submit() {
                        onAdd()
                        dismiss()
                    }
                }
            }
        }
        .task(id: viewModel.search.searchKey) {
            await viewModel.search.search()
        }
    }

    @ViewBuilder
    private var details: some View {
        if let item = viewModel.selectedItem {
            Button {
                viewModel.selectedItem = nil
            } label: {
                Text(viewModel.detailText(for: item))
                    .font(Constants.Fonts.body)
                    .fontWeight(.bold)
                    .foregroundStyle(Constants.Colors.textOnHighlight)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Constants.Padding.screenHorizontal - 4)
                    .background(Constants.Colors.textSecondary, in: Capsule())
            }
            .buttonStyle(.plain)
        } else {
            VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
                TextField(prompt, text: Bindable(viewModel.search).query)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .padding(Constants.Padding.screenHorizontal - 4)
                    .background(Constants.Colors.textOnHighlight, in: Capsule())
                    .overlay {
                        Capsule()
                            .stroke(Constants.Colors.fieldStroke)
                    }
                    .shadow(color: Constants.Colors.highlight.opacity(0.42), radius: 13.5)

                ForEach(viewModel.resultsToShow) { item in
                    Button {
                        viewModel.selectedItem = item
                    } label: {
                        CatalogItemRow(item: item)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                }

                if let message = viewModel.search.message {
                    Text(message)
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.textSecondary)
                }
            }
        }
    }

    @ViewBuilder
    private var errorText: some View {
        if let errorMessage = viewModel.errorMessage {
            Text(errorMessage)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.error)
        }
    }

}

#Preview {
    AddShelfSheet {}
}
