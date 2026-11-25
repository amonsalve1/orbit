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
        if sessionStore.session == nil {
            LoginView()
        } else {
            TabShellView()
        }
    }

}

#Preview {
    RootView()
        .environment(SessionStore.shared)
}
