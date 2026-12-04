//
//  PromptAnswerSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import PhotosUI
import SwiftUI

struct PromptAnswerSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel

    let groupName: String
    let onAnswer: () -> Void

    // MARK: - Constants

    private let photoTitle = "+ tap to add photo"
    private let recordTitle = "+ tap to record"
    private let stopTitle = "tap to stop"

    // MARK: - Init

    init(prompt: Prompt, groupName: String, onAnswer: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(prompt: prompt))
        self.groupName = groupName
        self.onAnswer = onAnswer
    }

    // MARK: - UI

    var body: some View {
        OrbitSheet(spacing: Constants.Padding.screenHorizontal) {
            Text(viewModel.prompt.text)
                .font(Constants.Fonts.prompt)
                .tracking(-0.6)
                .foregroundStyle(Constants.Colors.textPrimary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)

            photoPicker
            recorder
            errorText

            Spacer(minLength: 0)

            GlowButton(
                title: "send to \(groupName)",
                isEnabled: viewModel.canSubmit,
                isFilled: viewModel.canSubmit
            ) {
                Task {
                    if await viewModel.submit() {
                        onAnswer()
                        dismiss()
                    }
                }
            }
        }
        .onChange(of: viewModel.photoItem) {
            Task { await viewModel.loadPhoto() }
        }
    }

    private var photoPicker: some View {
        PhotosPicker(selection: $viewModel.photoItem, matching: .images) {
            ZStack {
                RoundedRectangle(cornerRadius: Constants.Radius.sheetField)
                    .fill(Constants.Colors.field)

                if let photo = viewModel.photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                } else {
                    Text(photoTitle)
                        .font(Constants.Fonts.body)
                        .foregroundStyle(Constants.Colors.textPrimary)
                }
            }
            .frame(height: Constants.Sizes.answerPhoto)
            .clipShape(RoundedRectangle(cornerRadius: Constants.Radius.sheetField))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.Radius.sheetField)
                    .stroke(Constants.Colors.sheetFieldStroke)
            }
            .shadow(color: Constants.Colors.highlight.opacity(viewModel.photo == nil ? 0.42 : 0), radius: 13.5)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var recorder: some View {
        let audio = viewModel.recorder

        Group {
            if audio.recording != nil {
                HStack(spacing: Constants.Padding.stackSpacing) {
                    Button {
                        audio.togglePlayback()
                    } label: {
                        Image(systemName: audio.isPlaying ? "stop.fill" : "play.fill")
                            .contentTransition(.symbolEffect(.replace))
                            .foregroundStyle(Constants.Colors.textOnHighlight)
                            .frame(width: Constants.Sizes.playButton, height: Constants.Sizes.playButton)
                            .background(Constants.Colors.textSecondary, in: Circle())
                    }
                    .buttonStyle(PressButtonStyle())

                    WaveformView(levels: audio.levels)
                        .frame(height: Constants.Sizes.waveform)

                    Text(viewModel.durationText)
                        .font(Constants.Fonts.body)
                        .foregroundStyle(Constants.Colors.textSecondary)
                }
                .padding(.horizontal, Constants.Padding.screenHorizontal)
            } else {
                Button {
                    Task { await viewModel.toggleRecording() }
                } label: {
                    recordLabel(isRecording: audio.isRecording, levels: audio.levels)
                }
                .buttonStyle(PressButtonStyle())
                .sensoryFeedback(.impact(weight: .medium), trigger: audio.isRecording)
            }
        }
        .frame(height: Constants.Sizes.answerRecorder)
        .background(Constants.Colors.capsule, in: RoundedRectangle(cornerRadius: Constants.Radius.sheetField))
        .overlay {
            RoundedRectangle(cornerRadius: Constants.Radius.sheetField)
                .stroke(Constants.Colors.sheetFieldStroke)
        }
    }

    @ViewBuilder
    private func recordLabel(isRecording: Bool, levels: [Float]) -> some View {
        if isRecording {
            HStack(spacing: Constants.Padding.stackSpacing) {
                Circle()
                    .fill(Constants.Colors.error)
                    .frame(width: Constants.Sizes.moodDot, height: Constants.Sizes.moodDot)
                    .phaseAnimator([1, Constants.Motion.recordDim]) { content, opacity in
                        content
                            .opacity(opacity)
                    } animation: { _ in
                        Constants.Motion.recordBlink
                    }

                WaveformView(levels: levels, isLive: true)
                    .frame(height: Constants.Sizes.waveform)

                Text(stopTitle)
                    .font(Constants.Fonts.body)
                    .foregroundStyle(Constants.Colors.error)
            }
            .padding(.horizontal, Constants.Padding.screenHorizontal)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .transition(.opacity)
        } else {
            Text(recordTitle)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textSecondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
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
    PromptAnswerSheet(
        prompt: Prompt(answers: [], groupId: 1, id: 12, text: "show your desk during finals season", weekStart: "2026-11-30"),
        groupName: "home crew"
    ) {}
}
