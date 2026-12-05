//
//  MoodFamily+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

extension MoodFamily {

    var color: Color {
        switch self {
        case .bright:
            Color(hex: 0x6E7DFF)
        case .buzzing:
            Color(hex: 0x5FB8F0)
        case .steady:
            Color(hex: 0xA3A9F2)
        case .stretched:
            Color(hex: 0x7A55C8)
        case .heavy:
            Color(hex: 0xB5689E)
        }
    }

    var outline: [CGPoint] {
        MoodFamily.outlines[self] ?? []
    }

    var skinScale: CGFloat {
        self == .steady || self == .buzzing ? 1 : 1.04
    }

    private static let outlines: [MoodFamily: [CGPoint]] = {
        guard
            let url = Bundle.main.url(forResource: "mood_outlines", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let raw = try? JSONDecoder().decode([String: [[Double]]].self, from: data)
        else { return [:] }

        return raw.reduce(into: [:]) { result, entry in
            guard let family = MoodFamily(rawValue: entry.key) else { return }
            result[family] = entry.value.map { CGPoint(x: $0[0], y: $0[1]) }
        }
    }()

}
