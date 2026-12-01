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

    private let title = "check in"
    private let cancelTitle = "cancel"

    // MARK: - Init

    init(friendId: Int, name: String, onCheckIn: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(friendId: friendId))
        self.name = name
        self.onCheckIn = onCheckIn
    }

    // MARK: - UI

    var body: some View {
        NavigationStack {
            methodList
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        cancelButton
                    }
                }
        }
    }

    private var methodList: some View {
        List {
            Section("how did you catch up with \(name)?") {
                ForEach(CheckInMethod.allCases) { method in
                    methodButton(method)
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

    // MARK: - Supporting

    private func methodButton(_ method: CheckInMethod) -> some View {
        Button {
            Task {
                if await viewModel.checkIn(method) {
                    onCheckIn()
                    dismiss()
                }
            }
        } label: {
            HStack {
                Text(method.rawValue)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.textPrimary)

                Spacer()

                if viewModel.submittingMethod == method {
                    ProgressView()
                }
            }
        }
        .disabled(viewModel.submittingMethod != nil)
    }

}

#Preview {
    CheckInSheet(friendId: 2, name: "dani") {}
}
