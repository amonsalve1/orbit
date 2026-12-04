//
//  EntranceModifier.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct EntranceModifier: ViewModifier {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isVisible = false

    let step: Int

    // MARK: - UI

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .offset(y: isVisible || reduceMotion ? 0 : Constants.Motion.entranceRise)
            .onAppear {
                withAnimation(animation) {
                    isVisible = true
                }
            }
    }

    private var animation: Animation {
        reduceMotion ? Constants.Motion.reduced : Constants.Motion.entrance.delay(Double(step) * Constants.Motion.stagger)
    }

}

extension View {

    func entrance(step: Int = 0) -> some View {
        modifier(EntranceModifier(step: step))
    }

}
