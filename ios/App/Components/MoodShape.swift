//
//  MoodShape.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct MoodShape: Shape {

    // MARK: - Properties

    let family: MoodFamily

    // MARK: - UI

    func path(in rect: CGRect) -> Path {
        let points = family.outline.map { point in
            CGPoint(x: rect.minX + point.x * rect.width, y: rect.minY + point.y * rect.height)
        }

        var path = Path()
        guard let first = points.first else { return Path(ellipseIn: rect) }
        path.move(to: first)
        points.dropFirst().forEach { path.addLine(to: $0) }
        path.closeSubpath()
        return path
    }

}

#Preview {
    HStack {
        ForEach(MoodFamily.allCases, id: \.self) { family in
            MoodShape(family: family)
                .stroke(Constants.Colors.highlight)
                .frame(width: 56, height: 56)
        }
    }
    .padding()
    .background(Constants.Colors.background)
}
