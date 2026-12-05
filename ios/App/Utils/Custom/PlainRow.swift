//
//  PlainRow.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct PlainRow: ViewModifier {

    func body(content: Content) -> some View {
        content
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(
                EdgeInsets(
                    top: Constants.Padding.cardSpacing,
                    leading: Constants.Padding.screenHorizontal,
                    bottom: Constants.Padding.cardSpacing,
                    trailing: Constants.Padding.screenHorizontal
                )
            )
    }

}

extension View {

    func plainRow() -> some View {
        modifier(PlainRow())
    }

}
