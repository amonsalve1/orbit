//
//  MoodPickerSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct MoodPickerSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel

    let onSet: (Mood) -> Void

    // MARK: - Constants

    private let label = "HOW ARE YOU"
    private let setTitle = "set mood"
    private let columns = Array(repeating: GridItem(.flexible(), spacing: Constants.Padding.cardSpacing), count: 4)

    // MARK: - Init

    init(mood: Mood?, onSet: @escaping (Mood) -> Void) {
        _viewModel = State(initialValue: ViewModel(mood: mood))
        self.onSet = onSet
    }

    // MARK: - UI

    var body: some View {
        OrbitSheet(spacing: Constants.Padding.section, detents: [.large]) {
            header
            grid
            setButton
        }
        .sensoryFeedback(.selection, trigger: viewModel.selected)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
                Text(label)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)

                Text(viewModel.title)
                    .font(Constants.Fonts.title)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .contentTransition(.interpolate)
            }

            Spacer()

            MoodPlanet(mood: viewModel.selected, size: Constants.Sizes.moodPickerHero)
                .id(viewModel.selected)
                .transition(.scale(scale: Constants.Motion.revealScale).combined(with: .opacity))
        }
        .motion(Constants.Motion.select, value: viewModel.selected)
    }

    private var grid: some View {
        LazyVGrid(columns: columns, spacing: Constants.Padding.cardSpacing) {
            ForEach(viewModel.moods, id: \.self) { mood in
                cell(mood)
            }
        }
    }

    private var setButton: some View {
        GlowButton(title: setTitle, isFilled: true) {
            onSet(viewModel.selected)
            dismiss()
        }
    }

    // MARK: - Supporting

    private func cell(_ mood: Mood) -> some View {
        let isSelected = viewModel.selected == mood

        return Button {
            viewModel.selected = mood
        } label: {
            VStack(spacing: Constants.Padding.cardSpacing) {
                MoodPlanet(mood: mood, size: Constants.Sizes.moodPickerPlanet, faceAmount: 0)

                Text(mood.title)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(isSelected ? Constants.Colors.textPrimary : Constants.Colors.textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Constants.Padding.stackSpacing)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: Constants.Radius.card)
                        .fill(Constants.Colors.card)
                        .overlay {
                            RoundedRectangle(cornerRadius: Constants.Radius.card)
                                .stroke(Constants.Colors.sheetFieldStroke)
                        }
                }
            }
            .motion(Constants.Motion.select, value: isSelected)
        }
        .buttonStyle(PressButtonStyle())
    }

}

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            MoodPickerSheet(mood: .okay) { _ in }
        }
}
