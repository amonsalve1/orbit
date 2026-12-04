//
//  SendSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/2/26.
//

import SwiftUI

struct SendSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel

    let name: String
    let onSend: () -> Void

    // MARK: - Constants

    private let notePrompt = "send a note with your capsule"

    // MARK: - Init

    init(receiverId: Int, name: String, onSend: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(receiverId: receiverId))
        self.name = name
        self.onSend = onSend
    }

    // MARK: - UI

    var body: some View {
        OrbitSheet(spacing: Constants.Padding.stackSpacing) {
            Text("SEND A CAPSULE TO \(name)")
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)

            CapsuleTile(item: viewModel.selectedItem) {
                viewModel.isPicking = true
            }

            SheetField(label: "", prompt: notePrompt, text: $viewModel.note)
            errorText

            Spacer(minLength: 0)

            GlowButton(
                title: "send capsule to \(name)",
                isEnabled: viewModel.canSubmit,
                isFilled: viewModel.canSubmit
            ) {
                Task {
                    if await viewModel.submit() {
                        onSend()
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $viewModel.isPicking) {
            picker
        }
    }

    private var picker: some View {
        NavigationStack {
            CatalogSearchList { item in
                viewModel.selectedItem = item
                viewModel.isPicking = false
            }
            .navigationBarTitleDisplayMode(.inline)
            .screenBackground()
        }
        .presentationBackground(Constants.Colors.sheet)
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
    SendSheet(receiverId: 2, name: "dani") {}
}
