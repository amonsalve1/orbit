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
    @Namespace private var moodSelection

    // MARK: - Constants

    private let addTitle = "+ ADD"
    private let logOutTitle = "log out"
    private let editTitle = "edit"
    private let emptyShelfMessage = "nothing on your shelf yet"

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
                moodPicker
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
        ProfilePlanet(name: user.name, mood: viewModel.mood)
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

    private var moodPicker: some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            ForEach(viewModel.moods, id: \.self) { mood in
                moodButton(mood)
            }
        }
    }

    private func moodButton(_ mood: Mood) -> some View {
        let isSelected = viewModel.mood == mood

        return Button {
            Task { await viewModel.setMood(mood) }
        } label: {
            HStack(spacing: Constants.Padding.planetLabel) {
                Circle()
                    .fill(mood.color)
                    .frame(width: Constants.Sizes.moodPillDot, height: Constants.Sizes.moodPillDot)

                Text(mood.rawValue)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(isSelected ? Constants.Colors.textOnHighlight : Constants.Colors.textPrimary)
            }
            .padding(.horizontal, Constants.Padding.stackSpacing)
            .padding(.vertical, Constants.Padding.planetLabel)
            .background {
                if isSelected {
                    Capsule()
                        .fill(Constants.Colors.highlight)
                        .matchedGeometryEffect(id: Constants.Motion.moodPill, in: moodSelection)
                }
            }
            .overlay {
                Capsule()
                    .stroke(isSelected ? Constants.Colors.highlight : Constants.Colors.fieldStroke)
            }
            .motion(Constants.Motion.select, value: viewModel.mood)
        }
        .buttonStyle(PressButtonStyle())
        .sensoryFeedback(.selection, trigger: isSelected) { _, isNowSelected in
            isNowSelected
        }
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
            AddShelfSheet {
                Task { await viewModel.fetch() }
            }
        case .editProfile(let user):
            EditProfileSheet(user: user) {
                Task { await viewModel.fetch() }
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
