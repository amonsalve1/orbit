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

    private let addTitle = "+ ADD"
    private let logOutTitle = "log out"
    private let editTitle = "edit"
    private let emptyShelfMessage = "nothing on your shelf yet"
    private let moodLabel = "HOW ARE YOU"
    private let moodDetail = "friends see this on your planet"
    private let changeTitle = "change"

    // MARK: - UI

    var body: some View {
        content
            .toolbar {
                menu
            }
            .task {
                await viewModel.fetch()
            }
            .sheet(item: $viewModel.sheet) { sheet in
                sheetContent(sheet)
            }
            .alert(viewModel.alertMessage ?? "", isPresented: $viewModel.isShowingAlert) {}
    }

    @ViewBuilder
    private var content: some View {
        if let me = viewModel.me {
            meList(me)
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetch() }
            }
        } else {
            LoadingView()
        }
    }

    private var menu: some View {
        Menu {
            if let user = viewModel.me?.user {
                Button(editTitle) {
                    viewModel.sheet = .editProfile(user)
                }
            }

            Button(logOutTitle, role: .destructive, action: viewModel.logOut)
        } label: {
            Image(systemName: "ellipsis")
                .foregroundStyle(Constants.Colors.textPrimary)
        }
    }

    // MARK: - Supporting

    private func meList(_ me: MeResponse) -> some View {
        ScrollView {
            VStack(spacing: Constants.Padding.stackSpacing) {
                capsule
                planet(me.user)
                header(me.user)
                moodHeader
                moodCard
                atmosphereHeader
                layers
            }
            .padding(.horizontal, Constants.Padding.screenHorizontal)
        }
        .refreshable {
            await viewModel.fetch()
        }
    }

    @ViewBuilder
    private var capsule: some View {
        if let send = viewModel.capsuleSend {
            CapsuleStack(send: send) {
                viewModel.sheet = .verdict(send)
            }
            .padding(.horizontal, -Constants.Padding.cardSpacing)
        }
    }

    private func planet(_ user: User) -> some View {
        ProfilePlanet(name: user.name, mood: viewModel.mood, photo: user.avatarUrl)
            .frame(height: Constants.Sizes.friendGlowInner)
            .motion(Constants.Motion.entrance, value: viewModel.mood)
    }

    private func header(_ user: User) -> some View {
        VStack(spacing: Constants.Padding.planetLabel) {
            Text(user.name)
                .font(Constants.Fonts.display)
                .tracking(0.69)

            Text(viewModel.detailText)
                .font(Constants.Fonts.caption)
        }
        .foregroundStyle(Constants.Colors.textPrimary)
    }

    private var moodCard: some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            MoodPlanet(mood: viewModel.mood ?? Mood.fallback, size: Constants.Sizes.moodCardPlanet)
                .id(viewModel.mood)
                .transition(.scale(scale: Constants.Motion.revealScale).combined(with: .opacity))

            VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
                Text(viewModel.moodTitle)
                    .font(Constants.Fonts.headline)
                    .foregroundStyle(Constants.Colors.textPrimary)

                Text(moodDetail)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }

            Spacer()

            Button(changeTitle) {
                viewModel.sheet = .mood
            }
            .buttonStyle(CapsuleButtonStyle())
        }
        .padding(Constants.Padding.card)
        .glassCard()
        .motion(Constants.Motion.entrance, value: viewModel.mood)
    }

    private var moodHeader: some View {
        Text(moodLabel)
            .font(Constants.Fonts.caption)
            .foregroundStyle(Constants.Colors.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, Constants.Padding.stackSpacing)
    }

    private var atmosphereHeader: some View {
        HStack {
            Text(viewModel.atmosphereTitle.uppercased())
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textPrimary)

            Spacer()

            Button {
                viewModel.sheet = .addItem
            } label: {
                Text(addTitle)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .padding(.horizontal, Constants.Padding.pillHorizontal)
                    .padding(.vertical, Constants.Stroke.card)
                    .overlay {
                        Capsule()
                            .stroke(Constants.Colors.textMuted)
                    }
            }
            .buttonStyle(.plain)
        }
        .padding(.top, Constants.Padding.section)
        .padding(.horizontal, Constants.Padding.planetLabel)
    }

    @ViewBuilder
    private var layers: some View {
        if viewModel.layers.isEmpty {
            Text(emptyShelfMessage)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textSecondary)
                .padding(.top, Constants.Padding.section)
        } else {
            VStack(spacing: 0) {
                ForEach(viewModel.layers, id: \.kind) { layer in
                    AtmosphereLayer(kind: layer.kind, items: layer.items) { shelfItem in
                        Task { await viewModel.remove(shelfItem) }
                    }
                }
            }
            .padding(.horizontal, -Constants.Padding.screenHorizontal)
            .padding(.top, Constants.Padding.stackSpacing)
        }
    }

    @ViewBuilder
    private func sheetContent(_ sheet: Sheet) -> some View {
        switch sheet {
        case .addItem:
            SearchSheet(mode: .add) {
                Task { await viewModel.fetch() }
            }
        case .editProfile(let user):
            EditProfileSheet(user: user) {
                Task { await viewModel.fetch() }
            }
        case .mood:
            MoodPickerSheet(mood: viewModel.mood) { mood in
                Task { await viewModel.setMood(mood) }
            }
        case .verdict(let send):
            VerdictSheet(send: send) {
                Task { await viewModel.fetch() }
            }
        }
    }

}

#Preview {
    NavigationStack {
        YouView()
    }
}
