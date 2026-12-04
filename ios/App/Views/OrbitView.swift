//
//  OrbitView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct OrbitView: View {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let title = "orbit"
    private let emptyMessage = "add friends to fill your orbit"
    private let hint = "tap a friend to open.\nhold to pulse."

    // MARK: - UI

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                camera(content(height: proxy.size.height), size: proxy.size)

                focusedPage
            }
        }
        .coordinateSpace(name: Constants.Motion.cameraSpace)
        .navigationTitle(viewModel.focusedFriend == nil ? title : "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if viewModel.focusedFriend != nil {
                ToolbarItem(placement: .topBarLeading) {
                    backButton
                }
            }
        }
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.isPageVisible) { _, isVisible in
            isVisible
        }
        .sensoryFeedback(.success, trigger: viewModel.pulsedFriend) { _, friend in
            friend != nil
        }
        .overlay(alignment: .bottomTrailing) {
            incomingButton
        }
        .overlay(alignment: .bottomLeading) {
            hintText
        }
        .fullScreenCover(isPresented: $viewModel.isShowingCatchUp) {
            Task { await viewModel.closeCatchUp() }
        } content: {
            CatchUpSheet()
        }
        .task {
            await viewModel.fetchFriends()
        }
    }

    @ViewBuilder
    private func content(height: CGFloat) -> some View {
        if let friends = viewModel.friends {
            if friends.isEmpty {
                EmptyStateView(symbol: "circle.circle", message: emptyMessage)
            } else {
                orbitMap(height: height)
            }
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetchFriends() }
            }
        } else {
            LoadingView()
        }
    }

    private func orbitMap(height: CGFloat) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                signalBanner
                    .zIndex(1)

                Spacer(minLength: 0)

                OrbitMapView(viewModel: viewModel) { friend, point in
                    focus(friend, at: point)
                }
                .containerRelativeFrame(.horizontal)
                .aspectRatio(1, contentMode: .fit)

                Spacer(minLength: Constants.Sizes.hintClearance)
            }
            .frame(minHeight: height)
        }
        .refreshable {
            await viewModel.fetchFriends()
        }
    }

    @ViewBuilder
    private var signalBanner: some View {
        if let friend = viewModel.signalFriend {
            Button {
                focus(friend, at: viewModel.focusPoint)
            } label: {
                SignalBanner(friend: friend)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Constants.Padding.screenHorizontal)
        }
    }

    @ViewBuilder
    private var hintText: some View {
        if viewModel.friends?.isEmpty == false, viewModel.focusedFriend == nil {
            Text(hint)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
                .padding(Constants.Padding.section)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var focusedPage: some View {
        if let friend = viewModel.focusedFriend {
            FriendPageView(friendId: friend.id)
                .scaleEffect(viewModel.isPageVisible ? 1 : Constants.Motion.pageScale)
                .opacity(viewModel.isPageVisible ? 1 : 0)
                .allowsHitTesting(viewModel.isPageVisible)
                .simultaneousGesture(edgeSwipe)
        }
    }

    private var backButton: some View {
        Button {
            unfocus()
        } label: {
            Image(systemName: "chevron.left")
                .foregroundStyle(Constants.Colors.textPrimary)
        }
    }

    private var edgeSwipe: some Gesture {
        DragGesture(minimumDistance: Constants.Motion.edgeWidth)
            .onEnded { value in
                if value.startLocation.x < Constants.Motion.edgeWidth,
                   value.translation.width > Constants.Motion.edgeDistance {
                    unfocus()
                }
            }
    }

    @ViewBuilder
    private var incomingButton: some View {
        if viewModel.newCount > 0, viewModel.focusedFriend == nil {
            IncomingButton(count: viewModel.newCount) {
                viewModel.isShowingCatchUp = true
            }
            .padding(Constants.Padding.screenHorizontal)
        }
    }

    // MARK: - Supporting

    private func camera(_ view: some View, size: CGSize) -> some View {
        let point = viewModel.focusPoint
        let scale = Constants.Sizes.friendPhoto / (viewModel.focusedFriend?.ring.planetSize ?? Constants.Sizes.planet)
        let target = CGPoint(x: size.width / 2, y: Constants.Motion.cameraTargetY)
        let isZoomed = viewModel.isZoomed && !reduceMotion

        return view
            .scaleEffect(
                isZoomed ? scale : 1,
                anchor: UnitPoint(x: point.x / max(size.width, 1), y: point.y / max(size.height, 1))
            )
            .offset(x: isZoomed ? target.x - point.x : 0, y: isZoomed ? target.y - point.y : 0)
            .opacity(viewModel.isPageVisible ? 0 : 1)
            .allowsHitTesting(viewModel.focusedFriend == nil)
    }

    private func focus(_ friend: Friend, at point: CGPoint) {
        guard viewModel.focusedFriend == nil else { return }
        viewModel.focusPoint = point
        viewModel.focusedFriend = friend

        withAnimation(reduceMotion ? Constants.Motion.reduced : Constants.Motion.zoom) {
            viewModel.isZoomed = true
        }

        withAnimation(Constants.Motion.reveal.delay(reduceMotion ? 0 : Constants.Motion.revealDelay)) {
            viewModel.isPageVisible = true
        }
    }

    private func unfocus() {
        withAnimation(Constants.Motion.hide) {
            viewModel.isPageVisible = false
        }

        withAnimation(Constants.Motion.unzoom.delay(Constants.Motion.revealDelay / 2)) {
            viewModel.isZoomed = false
        } completion: {
            viewModel.focusedFriend = nil
        }
    }

}

#Preview {
    NavigationStack {
        OrbitView()
    }
}
