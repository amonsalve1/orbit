//
//  MotionModifier.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct MotionModifier<Value: Equatable>: ViewModifier {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let animation: Animation
    let value: Value

    // MARK: - UI

    func body(content: Content) -> some View {
        content
            .animation(reduceMotion ? Constants.Motion.reduced : animation, value: value)
    }

}

extension View {

    func motion<Value: Equatable>(_ animation: Animation, value: Value) -> some View {
        modifier(MotionModifier(animation: animation, value: value))
    }

    func cameraFade(_ isVisible: Bool) -> some View {
        opacity(isVisible ? 1 : 0)
            .motion(isVisible ? Constants.Motion.pageReveal : Constants.Motion.chromeFade, value: isVisible)
    }

}
