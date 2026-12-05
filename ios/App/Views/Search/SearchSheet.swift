//
//  SearchSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SearchSheet: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: ViewModel
    @FocusState private var isFieldFocused: Bool
    @Namespace private var tabSelection

    let onDone: () -> Void

    // MARK: - Constants

    private let shelfTitle = "ON YOUR SHELF"
    private let friendsTitle = "YOUR FRIENDS ARE INTO"
    private let topTitle = "TOP RESULT"
    private let shimmerRows = 4

    // MARK: - Init

    init(mode: Mode, onDone: @escaping () -> Void) {
        _viewModel = State(initialValue: ViewModel(mode: mode))
        self.onDone = onDone
    }

    // MARK: - UI

    var body: some View {
        OrbitSheet(spacing: Constants.Padding.stackSpacing, detents: [.large]) {
            if let selected = viewModel.selected {
                SearchConfirmView(viewModel: viewModel, item: selected) {
                    onDone()
                    dismiss()
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                browse
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .motion(Constants.Motion.select, value: viewModel.selected)
        .task {
            await viewModel.loadSuggestions()
        }
        .task(id: viewModel.searchKey) {
            await viewModel.search()
        }
    }

    private var browse: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
            Text(viewModel.title)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)

            field
            tabs

            ScrollView {
                results
                    .padding(.top, Constants.Padding.cardSpacing)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }

    private var field: some View {
        HStack(spacing: Constants.Padding.stackSpacing) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Constants.Colors.textSecondary)

            TextField(viewModel.prompt, text: $viewModel.query)
                .font(Constants.Fonts.headline)
                .foregroundStyle(Constants.Colors.textPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($isFieldFocused)

            if !viewModel.query.isEmpty {
                Button {
                    viewModel.query = ""
                } label: {
                    Image(systemName: "xmark")
                        .font(Constants.Fonts.caption)
                        .foregroundStyle(Constants.Colors.textSecondary)
                }
                .buttonStyle(PressButtonStyle())
            }
        }
        .padding(Constants.Padding.screenHorizontal)
        .background(Constants.Colors.field, in: RoundedRectangle(cornerRadius: Constants.Radius.field))
        .overlay {
            RoundedRectangle(cornerRadius: Constants.Radius.field)
                .stroke(isFieldFocused ? Constants.Colors.accent : Constants.Colors.fieldStroke, lineWidth: Constants.Stroke.card)
        }
        .motion(Constants.Motion.select, value: isFieldFocused)
    }

    private var tabs: some View {
        HStack(spacing: 0) {
            ForEach(viewModel.kinds, id: \.self) { kind in
                Button {
                    withAnimation(Constants.Motion.select) {
                        viewModel.kind = kind
                    }
                } label: {
                    Text(kind.searchTitle)
                        .font(Constants.Fonts.body)
                        .foregroundStyle(viewModel.kind == kind ? Constants.Colors.textPrimary : Constants.Colors.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Constants.Padding.pillHorizontal)
                        .background {
                            if viewModel.kind == kind {
                                RoundedRectangle(cornerRadius: Constants.Radius.tile)
                                    .fill(Constants.Colors.card)
                                    .overlay {
                                        RoundedRectangle(cornerRadius: Constants.Radius.tile)
                                            .stroke(Constants.Colors.sheetFieldStroke)
                                    }
                                    .matchedGeometryEffect(id: Constants.Motion.searchTab, in: tabSelection)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(Constants.Padding.planetLabel)
        .background(Constants.Colors.field, in: RoundedRectangle(cornerRadius: Constants.Radius.field))
        .sensoryFeedback(.selection, trigger: viewModel.kind)
    }

    @ViewBuilder
    private var results: some View {
        switch viewModel.phase {
        case .idle:
            suggestions
        case .loading:
            shimmer
        case .results(let items):
            resultList(items)
        case .empty:
            message(viewModel.emptyTitle, detail: viewModel.kind.searchHint)
        case .unavailable:
            message(viewModel.unavailableTitle, detail: nil)
        case .failed(let error):
            message(error, detail: nil)
        }
    }

    private var suggestions: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.section) {
            if !viewModel.shelfItems.isEmpty {
                VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
                    sectionTitle(shelfTitle)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(alignment: .top, spacing: Constants.Padding.stackSpacing) {
                            ForEach(viewModel.shelfItems) { item in
                                shelfCover(item)
                            }
                        }
                    }
                }
            }

            if !viewModel.friendPicks.isEmpty {
                VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
                    sectionTitle(friendsTitle)

                    ForEach(viewModel.friendPicks) { pick in
                        row(pick.item, detail: pick.detail, person: pick.name, photo: pick.photo)
                    }
                }
            }
        }
    }

    private var shimmer: some View {
        VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
            ForEach(0..<shimmerRows, id: \.self) { _ in
                HStack(spacing: Constants.Padding.stackSpacing) {
                    RoundedRectangle(cornerRadius: Constants.Radius.tileDuration)
                        .frame(width: Constants.Sizes.searchRowCover, height: Constants.Sizes.searchRowCover)

                    VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
                        Capsule()
                            .frame(width: Constants.Sizes.shimmerTitle, height: Constants.Padding.pillHorizontal)

                        Capsule()
                            .frame(width: Constants.Sizes.shimmerDetail, height: Constants.Padding.cardSpacing)
                    }
                }
            }
        }
        .foregroundStyle(Constants.Colors.placeholder)
        .phaseAnimator([Constants.Motion.shimmerLow, 1]) { content, opacity in
            content
                .opacity(opacity)
        } animation: { _ in
            Constants.Motion.shimmer
        }
    }

    // MARK: - Supporting

    private func resultList(_ items: [CatalogItem]) -> some View {
        VStack(alignment: .leading, spacing: Constants.Padding.stackSpacing) {
            if let top = items.first {
                topCard(top)
            }

            ForEach(items.dropFirst()) { item in
                row(item, detail: item.subtitle, person: nil, photo: nil)
            }
        }
    }

    private func topCard(_ item: CatalogItem) -> some View {
        Button {
            viewModel.selected = item
        } label: {
            HStack(spacing: Constants.Padding.stackSpacing) {
                SearchCover(item: item, width: Constants.Sizes.searchTopCover)

                VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
                    Text(topTitle)
                        .font(Constants.Fonts.capsuleCaption)
                        .foregroundStyle(Constants.Colors.textSecondary)

                    Text(item.title)
                        .font(Constants.Fonts.title)
                        .foregroundStyle(Constants.Colors.textPrimary)

                    if let subtitle = item.subtitle {
                        Text(subtitle)
                            .font(Constants.Fonts.caption)
                            .foregroundStyle(Constants.Colors.textSecondary)
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(Constants.Padding.card)
            .background(Constants.Colors.card, in: RoundedRectangle(cornerRadius: Constants.Radius.card))
        }
        .buttonStyle(PressButtonStyle())
    }

    private func row(_ item: CatalogItem, detail: String?, person: String?, photo: String?) -> some View {
        Button {
            viewModel.selected = item
        } label: {
            HStack(spacing: Constants.Padding.stackSpacing) {
                SearchCover(item: item, width: Constants.Sizes.searchRowCover * item.kind.coverAspect)
                    .frame(width: Constants.Sizes.searchRowCover)

                VStack(alignment: .leading, spacing: Constants.Padding.planetLabel) {
                    Text(item.title)
                        .font(Constants.Fonts.headline)
                        .foregroundStyle(Constants.Colors.textPrimary)
                        .lineLimit(1)

                    HStack(spacing: Constants.Padding.cardSpacing) {
                        if let person {
                            GlassPlanet(text: person.initials, glow: .clear, size: Constants.Sizes.capsuleAvatar, photo: photo)
                        }

                        if let detail {
                            Text(detail)
                                .font(Constants.Fonts.caption)
                                .foregroundStyle(Constants.Colors.textSecondary)
                                .lineLimit(1)
                        }
                    }
                }

                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressButtonStyle())
    }

    private func shelfCover(_ item: CatalogItem) -> some View {
        Button {
            viewModel.selected = item
        } label: {
            VStack(alignment: .leading, spacing: Constants.Padding.cardSpacing) {
                SearchCover(item: item, width: Constants.Sizes.searchShelfCover)

                Text(item.title)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textPrimary)
                    .lineLimit(1)
                    .frame(width: Constants.Sizes.searchShelfCover, alignment: .leading)
            }
        }
        .buttonStyle(PressButtonStyle())
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(Constants.Fonts.caption)
            .foregroundStyle(Constants.Colors.textSecondary)
    }

    private func message(_ title: String, detail: String?) -> some View {
        VStack(spacing: Constants.Padding.cardSpacing) {
            Text(title)
                .font(Constants.Fonts.headline)
                .foregroundStyle(Constants.Colors.textPrimary)

            if let detail {
                Text(detail)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, Constants.Padding.screenTop)
    }

}

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            SearchSheet(mode: .send(receiverId: 2, name: "kai")) {}
        }
}
