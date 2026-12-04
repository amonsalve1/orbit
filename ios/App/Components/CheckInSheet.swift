//
//  CheckInSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import SwiftUI

struct CheckInSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel

    let name: String
    let onCheckIn: () -> Void

    // MARK: - Constants

    private let question = "how did you connect today?"
    private let saveTitle = "save manual log"

    // MARK: - Init

    init(friendId: Int, name: String, onCheckIn: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(friendId: friendId))
        self.name = name
        self.onCheckIn = onCheckIn
    }

    // MARK: - UI

    var body: some View {
        OrbitSheet {
            SheetSection(label: question) {
                FlowLayout(spacing: Constants.Padding.cardSpacing + 2) {
                    ForEach(viewModel.methods) { method in
                        methodChip(method)
                    }
                }
            }

            errorText

            Spacer(minLength: 0)

            GlowButton(title: saveTitle, isEnabled: viewModel.canSubmit, isFilled: viewModel.canSubmit) {
                Task {
                    if await viewModel.submit() {
                        onCheckIn()
                        dismiss()
                    }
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

    // MARK: - Supporting

    private func methodChip(_ method: CheckInMethod) -> some View {
        let isSelected = viewModel.method == method

        return Button {
            viewModel.method = method
        } label: {
            Text(method.title)
                .font(Constants.Fonts.body)
                .fontWeight(isSelected ? .bold : .regular)
                .foregroundStyle(isSelected ? Constants.Colors.textOnHighlight : Constants.Colors.textSecondary)
                .padding(.horizontal, Constants.Padding.section - Constants.Padding.planetLabel)
                .padding(.vertical, Constants.Padding.cardSpacing + 2)
                .background(isSelected ? Constants.Colors.textSecondary : .clear, in: Capsule())
                .overlay {
                    Capsule()
                        .stroke(Constants.Colors.fieldStroke)
                }
        }
        .buttonStyle(.plain)
    }

}

#Preview {
    CheckInSheet(friendId: 2, name: "dani") {}
}
