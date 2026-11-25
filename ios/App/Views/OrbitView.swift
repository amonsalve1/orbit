//
//  OrbitView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct OrbitView: View {

    // MARK: - UI

    var body: some View {
        EmptyStateView(symbol: "circle.circle", message: "nothing here yet")
            .navigationTitle("orbit")
    }

}

#Preview {
    NavigationStack {
        OrbitView()
    }
}
