//
//  OrbitCamera.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct OrbitCamera: ViewModifier {

    // MARK: - Properties

    var viewModel: OrbitView.ViewModel
    let size: CGSize

    // MARK: - UI

    func body(content: Content) -> some View {
        let focus = viewModel.focusPoint ?? .zero
        let target = viewModel.focusPoint == nil ? focus : viewModel.heroPoint ?? focus

        content
            .modifier(
                Zoom(
                    progress: viewModel.isZoomed ? 1 : 0,
                    scale: viewModel.focusPoint == nil ? 1 : Constants.Motion.zoomScale,
                    anchor: UnitPoint(x: focus.x / max(size.width, 1), y: focus.y / max(size.height, 1)),
                    travel: CGSize(width: target.x - focus.x, height: target.y - focus.y)
                )
            )
            .motion(Constants.Motion.zoom, value: viewModel.isZoomed)
            .allowsHitTesting(viewModel.page == nil)
    }

}

extension OrbitCamera {

    struct Zoom: ViewModifier, Animatable {

        // MARK: - Properties

        var progress: Double
        let scale: CGFloat
        let anchor: UnitPoint
        let travel: CGSize

        var animatableData: Double {
            get { progress }
            set { progress = newValue }
        }

        // MARK: - UI

        func body(content: Content) -> some View {
            content
                .scaleEffect(1 + (scale - 1) * progress, anchor: anchor)
                .offset(x: travel.width * progress, y: travel.height * progress)
                .opacity(min(1, 2 - 2 * progress))
        }

    }

}
