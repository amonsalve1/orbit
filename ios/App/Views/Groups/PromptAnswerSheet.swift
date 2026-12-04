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

    let onAnswer: () -> Void

    // MARK: - Constants

    private let title = "answer"
    private let photoTitle = "pick a photo"
    private let recordTitle = "record"
    private let stopTitle = "stop"
    private let recordedTitle = "voice clip ready"
    private let sendTitle = "send"
    private let cancelTitle = "cancel"

    // MARK: - Init

    init(prompt: Prompt, onAnswer: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(prompt: prompt))
        self.onAnswer = onAnswer
    }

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
                        sendButton
                    }
                }
                .onChange(of: viewModel.photoItem) {
                    Task { await viewModel.loadPhoto() }
                }
        }
    }

    private var form: some View {
        Form {
            Section(viewModel.prompt.text) {
                photoPicker
                recordButton
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.error)
            }
        }
        .font(Constants.Fonts.body)
    }

    private var photoPicker: some View {
        PhotosPicker(selection: $viewModel.photoItem, matching: .images) {
            if let photo = viewModel.photo {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: Constants.Radius.card))
            } else {
                Label(photoTitle, systemImage: "photo")
            }
        }
        .tint(Constants.Colors.accent)
    }

    private var recordButton: some View {
        Button {
            Task { await viewModel.toggleRecording() }
        } label: {
            if viewModel.recorder.isRecording {
                Label(stopTitle, systemImage: "stop.circle")
            } else if viewModel.recorder.recording != nil {
                Label(recordedTitle, systemImage: "checkmark.circle")
            } else {
                Label(recordTitle, systemImage: "mic")
            }
        }
        .tint(viewModel.recorder.isRecording ? Constants.Colors.error : Constants.Colors.accent)
    }

    private var cancelButton: some View {
        Button(cancelTitle) {
            dismiss()
        }
        .tint(Constants.Colors.accent)
    }

    private var sendButton: some View {
        Button(sendTitle) {
            Task {
                if await viewModel.submit() {
                    onAnswer()
                    dismiss()
                }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(!viewModel.canSubmit)
    }

}
