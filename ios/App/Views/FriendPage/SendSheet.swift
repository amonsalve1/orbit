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

    private let searchPrompt = "search"
    private let notePrompt = "why they'd like it"
    private let noResultsMessage = "nothing came up"
    private let sendTitle = "send"
    private let cancelTitle = "cancel"

    // MARK: - Init

    init(receiverId: Int, name: String, onSend: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(receiverId: receiverId))
        self.name = name
        self.onSend = onSend
    }

    // MARK: - UI

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("send to \(name)")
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

    @ViewBuilder
    private var content: some View {
        if let item = viewModel.selectedItem {
            noteForm(item)
        } else {
            searchList
        }
    }

    private var searchList: some View {
        List {
            kindPicker
            results
        }
        .searchable(
            text: $viewModel.query,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: searchPrompt
        )
        .task(id: viewModel.searchKey) {
            await viewModel.search()
        }
    }

    private var kindPicker: some View {
        Picker("", selection: $viewModel.kind) {
            ForEach(CatalogKind.allCases, id: \.self) { kind in
                Image(systemName: kind.symbol)
                    .tag(kind)
            }
        }
        .pickerStyle(.segmented)
        .listRowBackground(Color.clear)
    }

    @ViewBuilder
    private var results: some View {
        if let message = viewModel.searchMessage {
            messageRow(message)
        } else if let results = viewModel.results {
            if results.isEmpty {
                messageRow(noResultsMessage)
            } else {
                ForEach(results) { item in
                    Button {
                        viewModel.selectedItem = item
                    } label: {
                        itemRow(item)
                    }
                }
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
                    onSend()
                    dismiss()
                }
            }
        }
        .tint(Constants.Colors.accent)
        .disabled(!viewModel.canSubmit)
    }

    // MARK: - Supporting

    private func noteForm(_ item: CatalogItem) -> some View {
        Form {
            Section {
                Button {
                    viewModel.selectedItem = nil
                } label: {
                    itemRow(item)
                }
            }

            Section {
                TextField(notePrompt, text: $viewModel.note, axis: .vertical)
                    .font(Constants.Fonts.body)
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.error)
            }
        }
    }

    private func itemRow(_ item: CatalogItem) -> some View {
        VStack(alignment: .leading) {
            Text(item.title)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)

            if let subtitle = item.subtitle {
                Text(subtitle)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }
        }
    }

    private func messageRow(_ message: String) -> some View {
        Text(message)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textSecondary)
    }

}

#Preview {
    SendSheet(receiverId: 2, name: "dani") {}
}
