//
//  GroupsView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct GroupsView: View {

    // MARK: - UI

    var body: some View {
        EmptyStateView(symbol: "person.3", message: "nothing here yet")
            .navigationTitle("groups")
    }

}

#Preview {
    NavigationStack {
        GroupsView()
    }
}
