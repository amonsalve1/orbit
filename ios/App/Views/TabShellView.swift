//
//  TabShellView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct TabShellView: View {

    // MARK: - Properties

    @State private var selection: Tab = .system

    // MARK: - UI

    var body: some View {
        TabView(selection: $selection) {
            tab(OrbitView(), .system)
            tab(PlansView(), .plans)
            tab(FriendsView(), .signals)
            tab(GroupsView(), .groups)
            tab(YouView(), .profile)
        }
        .overlay(alignment: .bottom) {
            FloatingTabBar(selection: $selection)
        }
        .ignoresSafeArea(.keyboard)
    }

    // MARK: - Supporting

    private func tab(_ content: some View, _ tab: Tab) -> some View {
        NavigationStack {
            content
                .navigationBarTitleDisplayMode(.inline)
                .screenBackground()
                .safeAreaInset(edge: .bottom) {
                    Color.clear
                        .frame(height: Constants.Sizes.tabBar)
                }
        }
        .toolbar(.hidden, for: .tabBar)
        .tag(tab)
    }

}

extension TabShellView {

    enum Tab: CaseIterable {

        case system
        case plans
        case signals
        case groups
        case profile

        var title: String {
            switch self {
            case .system:
                "system"
            case .plans:
                "plans"
            case .signals:
                "friends"
            case .groups:
                "groups"
            case .profile:
                "profile"
            }
        }

    }

}

#Preview {
    TabShellView()
        .environment(SessionStore.shared)
}
