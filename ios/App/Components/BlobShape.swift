//
//  BlobShape.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct BlobShape: Shape {

    // MARK: - Properties

    let variant: Variant

    // MARK: - UI

    func path(in rect: CGRect) -> Path {
        let bounds = variant.bounds
        let tokens = variant.path.matches(of: /[MCZ]|-?\d*\.?\d+/).map { String($0.output) }
        var path = Path()
        var index = 0

        func point() -> CGPoint {
            let x = Double(tokens[index]) ?? 0
            let y = Double(tokens[index + 1]) ?? 0
            index += 2
            return CGPoint(
                x: rect.minX + (x - bounds.minX) / bounds.width * rect.width,
                y: rect.minY + (y - bounds.minY) / bounds.height * rect.height
            )
        }

        while index < tokens.count {
            let command = tokens[index]
            index += 1

            switch command {
            case "M":
                path.move(to: point())
            case "C":
                while index + 5 < tokens.count, Double(tokens[index]) != nil {
                    let control1 = point()
                    let control2 = point()
                    path.addCurve(to: point(), control1: control1, control2: control2)
                }
            default:
                path.closeSubpath()
            }
        }

        return path
    }

}

extension BlobShape {

    enum Variant: CaseIterable {

        case crescent
        case pebble
        case comet

        var path: String {
            switch self {
            case .crescent:
                "M319.474 156.987C323.072 170.476 321.419 188.585 294.196 168.654C282.931 160.407 266 180.184 266 166.223C266 152.262 279.099 139 296.626 139C306.349 139 317.53 149.695 319.474 156.987Z"
            case .pebble:
                "M270.5 420.302C271.609 428.802 268 452.802 248.5 450.802C235.667 449.486 224.5 443.302 227 430.802C229.5 418.302 241 411.302 245 409.302C255.373 404.115 269.391 411.802 270.5 420.302Z"
            case .comet:
                "M400 459C413.761 454.085 390 494.026 378 479.5C366 464.974 348.327 471.451 359 459C369.672 446.549 354.5 452 375.5 438C396.5 424 386.239 463.915 400 459Z"
            }
        }

        var bounds: CGRect {
            switch self {
            case .crescent:
                CGRect(x: 266, y: 139, width: 54.877, height: 38.5)
            case .pebble:
                CGRect(x: 226.647, y: 407.619, width: 44.033, height: 43.301)
            case .comet:
                CGRect(x: 355.709, y: 435.006, width: 48.454, height: 47.693)
            }
        }

        var hasStroke: Bool {
            self == .pebble
        }

    }

}

#Preview {
    HStack {
        ForEach(BlobShape.Variant.allCases, id: \.self) { variant in
            BlobShape(variant: variant)
                .fill(Constants.Colors.textOnHighlight)
                .frame(width: 52, height: 52 * variant.bounds.height / variant.bounds.width)
        }
    }
    .padding()
    .background(Constants.Colors.highlight)
}
