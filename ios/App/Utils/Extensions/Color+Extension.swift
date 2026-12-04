//
//  Color+Extension.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

extension Color {

    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    func mixed(with other: Color, amount: CGFloat) -> Color {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        var otherRed: CGFloat = 0, otherGreen: CGFloat = 0, otherBlue: CGFloat = 0, otherAlpha: CGFloat = 0
        UIColor(self).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        UIColor(other).getRed(&otherRed, green: &otherGreen, blue: &otherBlue, alpha: &otherAlpha)

        return Color(
            red: red * amount + otherRed * (1 - amount),
            green: green * amount + otherGreen * (1 - amount),
            blue: blue * amount + otherBlue * (1 - amount),
            opacity: alpha * amount + otherAlpha * (1 - amount)
        )
    }

}
