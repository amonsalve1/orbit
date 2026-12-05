//
//  FloatingTabBar.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct FloatingTabBar: View {

    // MARK: - Properties

    @Binding var selection: TabShellView.Tab

    @Namespace private var highlight

    // MARK: - UI

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabShellView.Tab.allCases, id: \.self) { tab in
                tabButton(tab)
            }
        }
        .padding(.horizontal, Constants.Padding.tabBarHorizontal)
        .frame(height: Constants.Sizes.tabBar)
        .background(Constants.Colors.navBar, in: Capsule())
        .overlay {
            Capsule()
                .stroke(Constants.Colors.cardStroke, lineWidth: Constants.Stroke.card)
        }
        .padding(.horizontal, Constants.Padding.screenHorizontal * 1.5)
        .sensoryFeedback(.selection, trigger: selection)
    }

    // MARK: - Supporting

    private func tabButton(_ tab: TabShellView.Tab) -> some View {
        let isSelected = selection == tab

        return Button {
            withAnimation(Constants.Motion.tab) {
                selection = tab
            }
        } label: {
            VStack(spacing: Constants.Padding.cardSpacing) {
                TabIcon(tab: tab, isSelected: isSelected)

                Text(tab.title)
                    .font(Constants.Fonts.tabLabel)
                    .fontWeight(isSelected ? .bold : .regular)
            }
            .foregroundStyle(isSelected ? Constants.Colors.textOnHighlight : Constants.Colors.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: Constants.Sizes.tabHighlight)
            .background {
                if isSelected {
                    Capsule()
                        .fill(Constants.Colors.highlight)
                        .matchedGeometryEffect(id: "highlight", in: highlight)
                }
            }
        }
        .buttonStyle(PressButtonStyle())
    }

}
