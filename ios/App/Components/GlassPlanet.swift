//
//  GlassPlanet.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct GlassPlanet: View {

    // MARK: - Properties

    let text: String
    let glow: Color
    let size: CGFloat
    var photo: String?

    // MARK: - UI

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Constants.Colors.planetLight, Constants.Colors.planetDark],
                    center: UnitPoint(x: 0.35, y: 0.3),
                    startRadius: 0,
                    endRadius: size * 0.7
                )
            )
            .overlay {
                Circle()
                    .stroke(Constants.Colors.cardStroke, lineWidth: Constants.Stroke.card)
            }
            .overlay {
                Text(text)
                    .font(Constants.Fonts.caption)
                    .foregroundStyle(Constants.Colors.textSecondary)
            }
            .overlay {
                if let url = photo?.mediaURL {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Color.clear
                    }
                    .clipShape(Circle())
                }
            }
            .frame(width: size, height: size)
            .shadow(color: glow.opacity(0.6), radius: size * 0.35)
    }

}

#Preview {
    GlassPlanet(text: "DO", glow: Mood.happy.color, size: 52)
        .padding()
        .background(Constants.Colors.background)
}
