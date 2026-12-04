//
//  OrbitView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct OrbitView: View {

    // MARK: - Properties

    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let title = "orbit"
    private let emptyMessage = "add friends to fill your orbit"
    private let catchUpTitle = "catch up"

    // MARK: - UI

    var body: some View {
        content
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                signalPill
            }
            .overlay(alignment: .bottom) {
                VStack(spacing: Constants.Padding.stackSpacing) {
                    pulseBanner
                    catchUpCard
                }
                .padding(.bottom, Constants.Padding.stackSpacing)
            }
            .sheet(isPresented: $viewModel.isShowingCatchUp) {
                Task { await viewModel.closeCatchUp() }
            } content: {
                CatchUpSheet()
            }
            .navigationDestination(item: $viewModel.selectedFriend) { friend in
                FriendPageView(friendId: friend.id)
            }
            .task {
                await viewModel.fetchFriends()
            }
    }

    @ViewBuilder
    private var content: some View {
        if let friends = viewModel.friends {
            if friends.isEmpty {
                EmptyStateView(symbol: "circle.circle", message: emptyMessage)
            } else {
                orbitMap
            }
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetchFriends() }
            }
        } else {
            LoadingView()
        }
    }

    private var orbitMap: some View {
        ScrollView {
            OrbitMapView(viewModel: viewModel)
                .containerRelativeFrame([.horizontal, .vertical])
        }
        .refreshable {
            await viewModel.fetchFriends()
        }
    }

    @ViewBuilder
    private var signalPill: some View {
        if let signalText = viewModel.signalText {
            Button {
                viewModel.selectedFriend = viewModel.signalFriend
            } label: {
                Text(signalText)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .padding(.horizontal, Constants.Padding.pillHorizontal)
                    .padding(.vertical, Constants.Padding.pillVertical)
                    .background(Constants.Colors.secondaryBackground, in: Capsule())
            }
        }
    }

    @ViewBuilder
    private var pulseBanner: some View {
        if let pulseMessage = viewModel.pulseMessage {
            Text(pulseMessage)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)
                .padding(.horizontal, Constants.Padding.screenHorizontal)
                .padding(.vertical, Constants.Padding.pillVertical)
                .background(Constants.Colors.secondaryBackground, in: Capsule())
        }
    }

    @ViewBuilder
    private var catchUpCard: some View {
        if viewModel.hasNew {
            Button {
                viewModel.isShowingCatchUp = true
            } label: {
                HStack {
                    Text(catchUpTitle)
                        .font(Constants.Fonts.headline)
                        .foregroundStyle(Constants.Colors.textPrimary)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundStyle(Constants.Colors.textSecondary)
                }
                .padding(Constants.Padding.card)
                .background(
                    Constants.Colors.secondaryBackground,
                    in: RoundedRectangle(cornerRadius: Constants.Radius.card)
                )
            }
            .padding(.horizontal, Constants.Padding.screenHorizontal)
        }
    }

}

#Preview {
    NavigationStack {
        OrbitView()
    }
}
