//
//  PlansView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct PlansView: View {

    // MARK: - UI

    var body: some View {
        EmptyStateView(symbol: "calendar", message: "nothing here yet")
            .navigationTitle("plans")
    }

}

#Preview {
    NavigationStack {
        PlansView()
    }
}
