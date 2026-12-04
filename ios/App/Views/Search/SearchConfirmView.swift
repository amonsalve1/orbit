//
//  SearchConfirmView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SearchConfirmView: View {

    // MARK: - Properties

    @State private var didFinish = false

    @Bindable var viewModel: SearchSheet.ViewModel

    let item: CatalogItem
    let onDone: () -> Void

    // MARK: - Constants

    private let notePrompt = "add a note. it opens when they try it"

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.section) {
            header

            Spacer(minLength: 0)

            cover
                .entrance()

            details
                .entrance(step: 1)

            Spacer(minLength: 0)

            if viewModel.isSending {
                noteField
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.error)
            }

            GlowButton(title: viewModel.actionTitle, isEnabled: !viewModel.isSubmitting, isFilled: true) {
                Task {
                    if await viewModel.submit() {
                        didFinish = true
                        onDone()
                    }
                }
            }
        }
        .sensoryFeedback(.success, trigger: didFinish)
    }

    private var header: some View {
        ZStack {
            Text(viewModel.title)
                .font(Constants.Fonts.capsuleCaption)
                .foregroundStyle(Constants.Colors.textSecondary)

            HStack {
                Button {
                    viewModel.selected = nil
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(Constants.Colors.textPrimary)
                        .frame(width: Constants.Sizes.bannerIcon, height: Constants.Sizes.bannerIcon)
                        .overlay {
                            Circle()
                                .stroke(Constants.Colors.fieldStroke, lineWidth: Constants.Stroke.hairline)
                        }
                }
                .buttonStyle(PressButtonStyle())

                Spacer()
            }
        }
    }

    private var cover: some View {
        SearchCover(item: item, width: Constants.Sizes.searchConfirmCover * item.kind.coverAspect, isLarge: true)
            .shadow(color: item.kind.layerColor.opacity(Constants.Opacity.coverGlow), radius: Constants.Sizes.coverGlow)
    }

    private var details: some View {
        VStack(spacing: Constants.Padding.planetLabel) {
            Text(item.title)
                .font(Constants.Fonts.title)
                .foregroundStyle(Constants.Colors.textPrimary)
                .multilineTextAlignment(.center)

            if let subtitle = item.subtitle {
                Text(subtitle)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }

            Text(item.kind.layerTitle)
                .font(Constants.Fonts.caption)
                .foregroundStyle(item.kind.layerColor)
                .padding(.top, Constants.Padding.cardSpacing)
        }
    }

    private var noteField: some View {
        TextField(notePrompt, text: $viewModel.note, axis: .vertical)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .lineLimit(1...3)
            .padding(Constants.Padding.screenHorizontal)
            .background(Constants.Colors.field, in: RoundedRectangle(cornerRadius: Constants.Radius.sheetField))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.Radius.sheetField)
                    .stroke(Constants.Colors.sheetFieldStroke)
            }
    }

}
