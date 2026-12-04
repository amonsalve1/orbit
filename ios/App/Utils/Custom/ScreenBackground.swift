//
//  ScreenBackground.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct ScreenBackground: ViewModifier {

    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background(Constants.Colors.background.ignoresSafeArea())
    }

}

extension View {

    func screenBackground() -> some View {
        modifier(ScreenBackground())
    }

}
