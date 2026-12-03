//
//  CatalogSearchList.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import SwiftUI

struct CatalogSearchList: View {

    // MARK: - Properties

    @State private var viewModel = ViewModel()

    let onPick: (CatalogItem) -> Void

    // MARK: - Constants

    private let searchPrompt = "search"
    private let noResultsMessage = "nothing came up"

    // MARK: - UI

    var body: some View {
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
        if let message = viewModel.message {
            messageRow(message)
        } else if let results = viewModel.results {
            if results.isEmpty {
                messageRow(noResultsMessage)
            } else {
                ForEach(results) { item in
                    Button {
                        onPick(item)
                    } label: {
                        CatalogItemRow(item: item)
                    }
                }
            }
        }
    }

    // MARK: - Supporting

    private func messageRow(_ message: String) -> some View {
        Text(message)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textSecondary)
    }

}

#Preview {
    NavigationStack {
        CatalogSearchList { _ in }
    }
}
