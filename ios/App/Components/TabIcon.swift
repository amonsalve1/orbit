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
    var isSelected = false

    // MARK: - UI

    var body: some View {
        icon
            .frame(height: Constants.Sizes.tabIcon)
            .keyframeAnimator(initialValue: CGFloat(1), trigger: isSelected) { content, scale in
                content
                    .scaleEffect(scale)
            } keyframes: { _ in
                KeyframeTrack {
                    SpringKeyframe(isSelected ? Constants.Motion.iconPop : 1, duration: 0.15)
                    SpringKeyframe(1, duration: 0.2)
                }
            }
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
