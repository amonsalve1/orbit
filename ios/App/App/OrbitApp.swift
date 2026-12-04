//
//  OrbitApp.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

@main
struct OrbitApp: App {

    // MARK: - Init

    init() {
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: Constants.Fonts.navTitle,
            .foregroundColor: UIColor(Constants.Colors.textPrimary)
        ]
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = UIColor(Constants.Colors.background)
        appearance.titleTextAttributes = titleAttributes
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }

    // MARK: - UI

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(SessionStore.shared)
                .preferredColorScheme(.dark)
                .tint(Constants.Colors.accent)
        }
    }

}
