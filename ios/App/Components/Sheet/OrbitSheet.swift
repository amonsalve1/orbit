//
//  OrbitSheet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct OrbitSheet<Content: View>: View {

    // MARK: - Properties

    let spacing: CGFloat
    let content: Content

    // MARK: - Init

    init(spacing: CGFloat = Constants.Padding.sheetSection, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    // MARK: - UI

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            Capsule()
                .fill(Constants.Colors.fieldStroke)
                .frame(width: Constants.Sizes.grabberWidth, height: Constants.Sizes.grabberHeight)
                .frame(maxWidth: .infinity)
                .padding(.top, Constants.Padding.pillHorizontal)
                .padding(.bottom, Constants.Padding.cardSpacing)

            content
        }
        .padding(.horizontal, Constants.Padding.screenHorizontal)
        .padding(.bottom, Constants.Padding.section)
        .frame(maxHeight: .infinity, alignment: .top)
        .presentationBackground(Constants.Colors.sheet)
        .presentationCornerRadius(Constants.Radius.sheet)
        .presentationDetents([.height(Constants.Sizes.sheetHeight), .large])
        .presentationDragIndicator(.hidden)
    }

}
