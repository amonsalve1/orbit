//
//  OrbitApp.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

@main
struct OrbitApp: App {

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(SessionStore.shared)
                .preferredColorScheme(.dark)
                .tint(Constants.Colors.accent)
        }
    }

}
