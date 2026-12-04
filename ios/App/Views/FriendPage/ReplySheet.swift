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

    let onReply: () -> Void

    // MARK: - Constants

    private let title = "reply"
    private let sendTitle = "send"
    private let cancelTitle = "cancel"

    // MARK: - Init

    init(shelfItem: ShelfItem, onReply: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(shelfItem: shelfItem))
        self.onReply = onReply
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
        }
    }

    private var form: some View {
        Form {
            Section(viewModel.shelfItem.item.title) {
                TextField(title, text: $viewModel.text, axis: .vertical)
                    .font(Constants.Fonts.body)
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

    private var sendButton: some View {
        Button(sendTitle) {
            Task {
                if await viewModel.submit() {
                    onReply()
                    dismiss()
                }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(!viewModel.canSubmit)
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
        )
    ) {}
}
