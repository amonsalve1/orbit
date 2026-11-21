//
//  LoadingView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/21/26.
//

import SwiftUI

struct LoadingView: View {

    // MARK: - UI

    var body: some View {
        ProgressView()
            .tint(Constants.Colors.textSecondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Constants.Colors.background)
    }

}

#Preview {
    LoadingView()
}
