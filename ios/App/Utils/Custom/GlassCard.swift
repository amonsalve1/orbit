//
//  GlassCard.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct GlassCard: ViewModifier {

    func body(content: Content) -> some View {
        content
            .background(Constants.Colors.card, in: RoundedRectangle(cornerRadius: Constants.Radius.card))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.Radius.card)
                    .stroke(Constants.Colors.cardStroke, lineWidth: Constants.Stroke.card)
            }
    }

}

extension View {

    func glassCard() -> some View {
        modifier(GlassCard())
    }

}
