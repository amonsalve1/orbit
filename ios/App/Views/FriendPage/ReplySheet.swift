//
//  ReplySheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/30/26.
//

import SwiftUI

struct ReplySheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel
    @State private var didSend = false
    @FocusState private var isFieldFocused: Bool

    let name: String
    let onReply: () -> Void

    // MARK: - Constants

    private let sendTitle = "send"

    // MARK: - Init

    init(shelfItem: ShelfItem, name: String, onReply: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(shelfItem: shelfItem))
        self.name = name
        self.onReply = onReply
    }

    // MARK: - UI

    var body: some View {
        OrbitSheet(spacing: Constants.Padding.screenHorizontal) {
            SheetHeader(title: "reply to \(name)", name: name)

            itemCard
                .entrance()

            field
                .entrance(step: 1)

            errorText

            Spacer(minLength: 0)

            GlowButton(title: sendTitle, isEnabled: viewModel.canSubmit, isFilled: viewModel.canSubmit) {
                Task {
                    if await viewModel.submit() {
                        didSend = true
                        onReply()
                        dismiss()
                    }
                }
            }
        }
        .sensoryFeedback(.success, trigger: didSend)
        .onAppear {
            isFieldFocused = true
        }
    }

    private var itemCard: some View {
        let item = viewModel.shelfItem.item

        return HStack(spacing: Constants.Padding.stackSpacing) {
            SearchCover(item: item, width: Constants.Sizes.searchTopCover * item.kind.coverAspect)
                .frame(width: Constants.Sizes.searchTopCover)

            VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
                Text(item.kind.layerTitle)
                    .font(Constants.Fonts.capsuleCaption)
                    .foregroundStyle(item.kind.layerColor)

                Text(item.title)
                    .font(Constants.Fonts.title)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .lineLimit(2)

                if let subtitle = item.subtitle {
                    Text(subtitle)
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(Constants.Padding.card)
        .background(Constants.Colors.card, in: RoundedRectangle(cornerRadius: Constants.Radius.card))
    }

    private var field: some View {
        TextField(viewModel.prompt(name: name), text: $viewModel.text, axis: .vertical)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .lineLimit(3...6)
            .textInputAutocapitalization(.never)
            .focused($isFieldFocused)
            .padding(Constants.Padding.screenHorizontal)
            .background(Constants.Colors.field, in: RoundedRectangle(cornerRadius: Constants.Radius.sheetField))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.Radius.sheetField)
                    .stroke(isFieldFocused ? Constants.Colors.accent : Constants.Colors.sheetFieldStroke)
            }
            .motion(Constants.Motion.select, value: isFieldFocused)
            .contentShape(Rectangle())
            .onTapGesture {
                isFieldFocused = true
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
    ReplySheet(
        shelfItem: ShelfItem(
            id: 31,
            item: CatalogItem(id: 101, imageUrl: nil, kind: .music, subtitle: "Frank Ocean", title: "Blonde"),
            shelf: "lately",
            timestamp: .now,
            youBoth: true
        ),
        name: "dani"
    ) {}
}
