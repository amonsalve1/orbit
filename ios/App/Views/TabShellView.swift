//
//  TabShellView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct TabShellView: View {

    // MARK: - UI

    var body: some View {
        TabView {
            tab(OrbitView(), title: "orbit", symbol: "circle.circle")
            tab(PlansView(), title: "plans", symbol: "calendar")
            tab(FriendsView(), title: "friends", symbol: "person.2")
            tab(GroupsView(), title: "groups", symbol: "person.3")
            tab(YouView(), title: "you", symbol: "person.crop.circle")
        }
        .tint(Constants.Colors.accent)
    }

    // MARK: - Supporting

    private func tab(_ content: some View, title: String, symbol: String) -> some View {
        NavigationStack {
            content
        }
        .tabItem {
            Label(title, systemImage: symbol)
        }
    }

}

#Preview {
    TabShellView()
        .environment(SessionStore.shared)
}
