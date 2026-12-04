//
//  LiveDot.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct LiveDot: View {

    var body: some View {
        Circle()
            .fill(Constants.Colors.accent)
            .frame(width: Constants.Sizes.liveDot, height: Constants.Sizes.liveDot)
            .shadow(color: Constants.Colors.accent, radius: 4)
    }

}
