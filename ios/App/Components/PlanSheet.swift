//
//  PlanSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/1/26.
//

import SwiftUI

struct PlanSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel

    let name: String
    let onPlan: () -> Void

    // MARK: - Constants

    private let planTitle = "plan"
    private let cancelTitle = "cancel"

    // MARK: - Init

    init(friendId: Int, name: String, start: String, end: String, onPlan: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(friendId: friendId, start: start, end: end))
        self.name = name
        self.onPlan = onPlan
    }

    // MARK: - UI

    var body: some View {
        NavigationStack {
            form
                .navigationTitle("plan with \(name)")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        cancelButton
                    }

                    ToolbarItem(placement: .confirmationAction) {
                        planButton
                    }
                }
        }
    }

    private var form: some View {
        Form {
            TextField("what's the plan?", text: $viewModel.title)
            DatePicker("when", selection: $viewModel.date, in: viewModel.range, displayedComponents: .date)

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

    private var planButton: some View {
        Button(planTitle) {
            Task {
                if await viewModel.submit() {
                    onPlan()
                    dismiss()
                }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(!viewModel.canSubmit)
    }

}

#Preview {
    PlanSheet(friendId: 3, name: "em", start: "2026-12-27", end: "2027-01-08") {}
}
