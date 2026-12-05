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

    private let activityTitle = "activity"
    private let activityPrompt = "12am late-night drive"
    private let dateTitle = "select a date"
    private let saveTitle = "save plan"

    // MARK: - Init

    init(friendId: Int, name: String, start: String, end: String, onPlan: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(friendId: friendId, start: start, end: end))
        self.name = name
        self.onPlan = onPlan
    }

    // MARK: - UI

    var body: some View {
        OrbitSheet {
            SheetHeader(title: "create a plan with \(name.firstName)", name: name)
            SheetField(label: activityTitle, prompt: activityPrompt, text: $viewModel.title)
            dates
            errorText

            Spacer(minLength: 0)

            GlowButton(title: saveTitle, isEnabled: viewModel.canSubmit) {
                Task {
                    if await viewModel.submit() {
                        onPlan()
                        dismiss()
                    }
                }
            }
        }
    }

    private var dates: some View {
        SheetSection(label: dateTitle) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Constants.Padding.stackSpacing) {
                    ForEach(viewModel.dates, id: \.self) { date in
                        SheetChip(title: viewModel.chipText(for: date), isSelected: viewModel.isSelected(date)) {
                            viewModel.date = date
                        }
                    }
                }
                .padding(Constants.Stroke.card)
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
    PlanSheet(friendId: 3, name: "em", start: "2026-12-27", end: "2027-01-08") {}
}
