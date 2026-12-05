//
//  PopInModifier.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct PopInModifier: ViewModifier {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasArrived = false

    let step: Int

    // MARK: - UI

    func body(content: Content) -> some View {
        content
            .scaleEffect(hasArrived || reduceMotion ? 1 : Constants.Motion.popStart)
            .opacity(hasArrived ? 1 : 0)
            .onAppear {
                withAnimation(animation) {
                    hasArrived = true
                }
            }
    }

    private var animation: Animation {
        reduceMotion
            ? Constants.Motion.reduced
            : Constants.Motion.pop.delay(Constants.Motion.popLead + Double(step) * Constants.Motion.popStagger)
    }

}

extension View {

    func popIn(step: Int = 0) -> some View {
        modifier(PopInModifier(step: step))
    }

}
