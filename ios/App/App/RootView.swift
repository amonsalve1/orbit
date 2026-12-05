//
//  RootView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

struct RootView: View {

    // MARK: - Properties

    @Environment(SessionStore.self) private var sessionStore

    // MARK: - UI

    var body: some View {
        ZStack {
            if sessionStore.session == nil {
                LoginView()
                    .transition(.opacity)
            } else {
                TabShellView()
                    .transition(.opacity)
            }
        }
        .motion(Constants.Motion.entrance, value: sessionStore.session == nil)
        .onChange(of: sessionStore.session == nil, initial: true) { _, isLoggedOut in
            if isLoggedOut {
                OrbitSocket.shared.stop()
            } else {
                OrbitSocket.shared.start()
            }
        }
    }

}

#Preview {
    RootView()
        .environment(SessionStore.shared)
}
