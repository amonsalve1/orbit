//
//  FriendsView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct FriendsView: View {

    // MARK: - UI

    var body: some View {
        EmptyStateView(symbol: "person.2", message: "nothing here yet")
            .navigationTitle("friends")
    }

}

#Preview {
    NavigationStack {
        FriendsView()
    }
}
