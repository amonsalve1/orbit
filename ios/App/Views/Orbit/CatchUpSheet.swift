//
//  CatchUpSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/3/26.
//

import SwiftUI

struct CatchUpSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let emptyMessage = "you're all caught up"
    private let personGap: CGFloat = 46
    private let stageGap: CGFloat = 121
    private let titleGap: CGFloat = 32
    private let captionGap: CGFloat = 37
    private let titleWidth: CGFloat = 202
    private let sendSpacing: CGFloat = 8
    private let fieldPadding: CGFloat = 10
    private let horizontalInset: CGFloat = 24
    private let closeInset: CGFloat = 21

    // MARK: - UI

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header

                content
            }
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $viewModel.selectedPerson) { person in
                FriendPageView(friendId: person.id)
            }
            .task {
                await viewModel.fetch()
            }
            .alert(viewModel.alertMessage ?? "", isPresented: $viewModel.isShowingAlert) {}
        }
    }

    private var header: some View {
        Text(viewModel.headerText)
            .font(Constants.Fonts.transmission)
            .foregroundStyle(Constants.Colors.textPrimary)
            .contentTransition(.numericText())
            .motion(Constants.Motion.select, value: viewModel.headerText)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .trailing) {
                closeButton
            }
            .padding(.horizontal, closeInset)
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image("transmission-close")
                .resizable()
                .frame(width: Constants.Sizes.transmissionClose, height: Constants.Sizes.transmissionClose)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var content: some View {
        if let entries = viewModel.entries {
            if entries.isEmpty {
                EmptyStateView(symbol: "checkmark.circle", message: emptyMessage)
            } else {
                pager(entries)
            }
        } else if let errorMessage = viewModel.errorMessage {
            ErrorStateView(message: errorMessage) {
                Task { await viewModel.fetch() }
            }
        } else {
            LoadingView()
        }
    }

    // MARK: - Supporting

    private func pager(_ entries: [FeedEntry]) -> some View {
        TabView(selection: $viewModel.selection) {
            ForEach(entries) { entry in
                page(entry)
                    .tag(Optional(entry.id))
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
    }

    private func page(_ entry: FeedEntry) -> some View {
        VStack(spacing: 0) {
            personRow(entry)
                .padding(.top, personGap)

            if let item = viewModel.catalogItem(for: entry) {
                transmission(entry, item: item)
                    .padding(.top, stageGap)
            }

            Spacer()

            if viewModel.canReply(to: entry) {
                sendBar(entry)
            }
        }
        .padding(.horizontal, horizontalInset)
        .padding(.bottom, Constants.Padding.stackSpacing)
    }

    private func personRow(_ entry: FeedEntry) -> some View {
        Button {
            viewModel.selectedPerson = viewModel.person(for: entry)
        } label: {
            HStack(spacing: Constants.Padding.stackSpacing) {
                GlassPlanet(
                    text: viewModel.person(for: entry)?.name.initials ?? "",
                    glow: .clear,
                    size: Constants.Sizes.friendPlanet,
                    photo: viewModel.person(for: entry)?.avatarUrl
                )

                VStack(alignment: .leading, spacing: sendSpacing) {
                    Text(viewModel.person(for: entry)?.name ?? "")
                        .font(Constants.Fonts.headline)

                    Text(viewModel.statusText(for: entry))
                        .font(Constants.Fonts.caption)
                }
                .foregroundStyle(Constants.Colors.textPrimary)

                Spacer()
            }
        }
        .buttonStyle(.plain)
    }

    private func transmission(_ entry: FeedEntry, item: CatalogItem) -> some View {
        VStack(spacing: 0) {
            TransmissionStage(item: item, isLocked: viewModel.isLocked(entry))

            Text(viewModel.itemTitle(for: entry))
                .font(Constants.Fonts.headline)
                .foregroundStyle(Constants.Colors.textPrimary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: titleWidth)
                .padding(.top, titleGap)

            if let caption = viewModel.captionText(for: entry) {
                Text(caption)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .padding(.top, captionGap)
            }
        }
    }

    private func sendBar(_ entry: FeedEntry) -> some View {
        HStack(spacing: sendSpacing) {
            TextField(
                "",
                text: $viewModel.replyText,
                prompt: Text(viewModel.prompt(for: entry)).foregroundStyle(Constants.Colors.textPrimary)
            )
                .font(Constants.Fonts.headline)
                .foregroundStyle(Constants.Colors.textPrimary)
                .textInputAutocapitalization(.never)
                .submitLabel(.send)
                .onSubmit {
                    Task { await viewModel.sendReply(to: entry) }
                }
                .padding(fieldPadding)
                .background {
                    RoundedRectangle(cornerRadius: Constants.Radius.field)
                        .fill(Constants.Colors.field.shadow(.inner(color: Constants.Colors.fieldShadow, radius: 2.5, y: 2)))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: Constants.Radius.field)
                        .stroke(Constants.Colors.fieldStroke)
                }

            Button {
                Task { await viewModel.sendReply(to: entry) }
            } label: {
                Image("transmission-send")
                    .resizable()
                    .frame(width: Constants.Sizes.transmissionSend, height: Constants.Sizes.transmissionSend)
                    .keyframeAnimator(initialValue: Launch(), trigger: viewModel.sentIds.count) { content, launch in
                        content
                            .scaleEffect(launch.scale)
                            .offset(y: launch.lift)
                            .opacity(launch.opacity)
                    } keyframes: { _ in
                        KeyframeTrack(\.lift) {
                            CubicKeyframe(-Constants.Motion.launchLift, duration: 0.3)
                            CubicKeyframe(0, duration: 0.01)
                        }
                        KeyframeTrack(\.scale) {
                            CubicKeyframe(Constants.Motion.launchScale, duration: 0.3)
                            SpringKeyframe(1, duration: 0.3)
                        }
                        KeyframeTrack(\.opacity) {
                            CubicKeyframe(0, duration: 0.3)
                            CubicKeyframe(1, duration: 0.25)
                        }
                    }
            }
            .buttonStyle(PressButtonStyle())
            .sensoryFeedback(.success, trigger: viewModel.sentIds.count)
            .opacity(viewModel.canSend ? 1 : 0.6)
            .disabled(!viewModel.canSend)
        }
    }

}

extension CatchUpSheet {

    struct Launch {

        var lift: CGFloat = 0
        var scale: CGFloat = 1
        var opacity: Double = 1

    }

}

#Preview {
    CatchUpSheet()
}
