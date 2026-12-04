//
//  GradientOrb.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct GradientOrb: View {

    // MARK: - Properties

    let color: Color
    let size: CGFloat

    // MARK: - UI

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Constants.Colors.highlight, color, color.opacity(0.7)],
                    center: UnitPoint(x: 0.3, y: 0.25),
                    startRadius: 0,
                    endRadius: size * 0.8
                )
            )
            .frame(width: size, height: size)
            .shadow(color: color.opacity(0.5), radius: size * 0.25)
    }

}

#Preview {
    GradientOrb(color: Constants.Colors.moodQuiet, size: 48)
        .padding()
        .background(Constants.Colors.background)
}
