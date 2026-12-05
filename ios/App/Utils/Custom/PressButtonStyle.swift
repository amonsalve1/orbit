//
//  PressButtonStyle.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct PressButtonStyle: ButtonStyle {

    // MARK: - UI

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .pressEffect(configuration.isPressed)
    }

}

extension View {

    func pressEffect(_ isPressed: Bool) -> some View {
        scaleEffect(isPressed ? Constants.Motion.pressScale : 1)
            .brightness(isPressed ? Constants.Motion.pressBrightness : 0)
            .animation(Constants.Motion.press, value: isPressed)
    }

}
