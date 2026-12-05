//
//  SheetQuote.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SheetQuote: View {

    // MARK: - Properties

    let text: String

    // MARK: - UI

    var body: some View {
        Text(text)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Constants.Padding.section - Constants.Padding.planetLabel)
            .padding(.vertical, Constants.Padding.section - Constants.Padding.planetLabel)
            .background(Constants.Colors.field, in: RoundedRectangle(cornerRadius: Constants.Radius.sheetField))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.Radius.sheetField)
                    .stroke(Constants.Colors.sheetFieldStroke)
            }
    }

}
