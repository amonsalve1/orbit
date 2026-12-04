//
//  TabIcon.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct TabIcon: View {

    // MARK: - Properties

    let tab: TabShellView.Tab

    // MARK: - UI

    var body: some View {
        icon
            .frame(height: Constants.Sizes.tabIcon)
    }

    @ViewBuilder
    private var icon: some View {
        switch tab {
        case .system:
            ZStack {
                asset("tab-system-ring")
                    .frame(width: Constants.Sizes.tabIcon, height: Constants.Sizes.tabIcon)

                asset("tab-system-dot")
                    .frame(width: Constants.Sizes.tabSystemDot, height: Constants.Sizes.tabSystemDot)
            }
        case .plans:
            asset("tab-plans")
        case .signals:
            asset("tab-signals")
        case .groups:
            asset("tab-groups")
                .frame(height: Constants.Sizes.tabGroupsIcon)
                .rotationEffect(.degrees(-9.24))
        case .profile:
            asset("tab-profile")
        }
    }

    // MARK: - Supporting

    private func asset(_ name: String) -> some View {
        Image(name)
            .resizable()
            .scaledToFit()
    }

}
