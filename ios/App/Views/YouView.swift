//
//  YouView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct YouView: View {

    // MARK: - Properties

    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let logOutTitle = "log out"

    // MARK: - UI

    var body: some View {
        EmptyStateView(symbol: "person.crop.circle", message: viewModel.user?.name ?? "")
            .navigationTitle("you")
            .toolbar {
                logOutButton
            }
    }

    private var logOutButton: some View {
        Button(logOutTitle, action: viewModel.logOut)
            .font(Constants.Fonts.body)
            .tint(Constants.Colors.accent)
    }

}

#Preview {
    NavigationStack {
        YouView()
    }
}
