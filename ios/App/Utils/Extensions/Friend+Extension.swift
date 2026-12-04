//
//  Friend+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/27/26.
//

import SwiftUI

extension Friend {

    var moodColor: Color {
        mood?.color ?? Constants.Colors.moodUnknown
    }

    var ring: Ring {
        Ring(signalDays: signalDays)
    }

    var signalText: String {
        signalDays.signalText
    }

    var blob: BlobShape.Variant? {
        hereNow ? nil : BlobShape.Variant.allCases[id % BlobShape.Variant.allCases.count]
    }

    var planetSize: CGSize {
        let size = ring.planetSize
        guard let blob else { return CGSize(width: size, height: size) }
        let scale = size / max(blob.bounds.width, blob.bounds.height)
        return CGSize(width: blob.bounds.width * scale, height: blob.bounds.height * scale)
    }

}
