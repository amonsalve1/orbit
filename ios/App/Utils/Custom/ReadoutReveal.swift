//
//  ReadoutReveal.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct ReadoutReveal: ViewModifier {

    // MARK: - Properties

    let isRevealed: Bool
    let distance: CGFloat
    let animation: Animation

    // MARK: - UI

    func body(content: Content) -> some View {
        content
            .opacity(isRevealed ? 1 : 0)
            .offset(y: isRevealed ? 0 : distance)
            .blur(radius: isRevealed ? 0 : distance / 2)
            .animation(animation, value: isRevealed)
    }

}
