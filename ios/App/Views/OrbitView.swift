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

    @Binding var isTabBarHidden: Bool

    // MARK: - Constants

    private let title = "orbit"
    private let emptyMessage = "add friends to fill your orbit"
    private let hint = "tap a friend to open.\nhold to pulse."

    // MARK: - UI

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                content(height: proxy.size.height)
                    .modifier(OrbitCamera(viewModel: viewModel, size: proxy.size))

                focusedPage
            }
        }
        .coordinateSpace(name: Constants.Motion.cameraSpace)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                titleText
            }

            ToolbarItem(placement: .topBarLeading) {
                backButton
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
        .onChange(of: viewModel.socket.incomingPulse) { _, pulse in
            if let pulse {
                viewModel.receivePulse(pulse)
            }
        }
        .onChange(of: viewModel.socket.presenceCount) {
            Task { await viewModel.fetchFriends() }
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

    private var titleText: some View {
        Text(title)
            .font(Constants.Fonts.title)
            .foregroundStyle(Constants.Colors.textPrimary)
            .cameraFade(!viewModel.isZoomed)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var signalBanner: some View {
        if let friend = viewModel.signalFriend {
            Button {
                focus(friend, at: nil)
            } label: {
                SignalBanner(friend: friend)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Constants.Padding.screenHorizontal)
            .cameraFade(!viewModel.isZoomed)
        }
    }

    @ViewBuilder
    private var hintText: some View {
        if viewModel.friends?.isEmpty == false {
            Text(hint)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
                .padding(Constants.Padding.section)
                .cameraFade(!viewModel.isZoomed)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var focusedPage: some View {
        if let page = viewModel.page, let flight = viewModel.flight {
            FriendPageView(viewModel: page, flight: flight)
                .allowsHitTesting(viewModel.isLanded)
                .simultaneousGesture(edgeSwipe)
                .onPreferenceChange(FriendStage.HeroPoint.self) { point in
                    track(point)
                }
        }
    }

    private var backButton: some View {
        Button {
            unfocus()
        } label: {
            Image(systemName: "chevron.left")
                .foregroundStyle(Constants.Colors.textPrimary)
        }
        .cameraFade(viewModel.isPageVisible)
        .allowsHitTesting(viewModel.isLanded)
        .accessibilityHidden(viewModel.page == nil)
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
        if viewModel.newCount > 0 {
            IncomingButton(count: viewModel.newCount) {
                viewModel.isShowingCatchUp = true
            }
            .padding(Constants.Padding.screenHorizontal)
            .cameraFade(!viewModel.isZoomed)
            .allowsHitTesting(viewModel.page == nil)
        }
    }

    // MARK: - Supporting

    private func pause(_ seconds: Double) async {
        try? await Task.sleep(for: .seconds(reduceMotion ? Constants.Motion.reducedDuration : seconds))
    }

    private func focus(_ friend: Friend, at point: CGPoint?) {
        guard viewModel.page == nil else { return }
        viewModel.focus(friend, at: reduceMotion ? nil : point, isFlipped: reduceMotion)
    }

    private func track(_ point: CGPoint?) {
        guard let point else { return }

        if viewModel.heroPoint == nil {
            viewModel.heroPoint = point
            zoomIn()
        } else if viewModel.isLanded {
            viewModel.heroPoint = point
        }
    }

    private func zoomIn() {
        isTabBarHidden = true
        viewModel.isZoomed = true
        viewModel.isPageVisible = true

        Task {
            await pause(Constants.Motion.zoomDuration)
            viewModel.isLanded = true
            guard !reduceMotion else { return }

            try? await Task.sleep(for: Constants.Motion.flipDelay)
            if viewModel.isLanded {
                viewModel.page?.isFlipped = true
            }
        }
    }

    private func unfocus() {
        guard viewModel.isLanded, let page = viewModel.page else { return }
        viewModel.isLanded = false

        Task {
            if page.isFlipped, !reduceMotion {
                page.isFlipped = false
                try? await Task.sleep(for: Constants.Motion.unflipWait)
            }

            viewModel.isPageVisible = false
            await pause(Constants.Motion.chromeFadeDuration)

            isTabBarHidden = false
            viewModel.isZoomed = false
            await pause(Constants.Motion.zoomDuration)

            viewModel.clearFocus()
            await viewModel.fetchFriends()
        }
    }

}

#Preview {
    NavigationStack {
        OrbitView(isTabBarHidden: .constant(false))
    }
}
