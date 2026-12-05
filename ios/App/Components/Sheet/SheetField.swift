//
//  SheetField.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SheetField: View {

    // MARK: - Properties

    let label: String
    let prompt: String

    @Binding var text: String

    var isMultiline = false

    // MARK: - UI

    var body: some View {
        SheetSection(label: label) {
            input
        }
    }

    private var input: some View {
        TextField(prompt, text: $text, axis: isMultiline ? .vertical : .horizontal)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .lineLimit(isMultiline ? 3...6 : 1...1)
            .padding(Constants.Padding.screenHorizontal)
            .background(Constants.Colors.field, in: RoundedRectangle(cornerRadius: Constants.Radius.sheetField))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.Radius.sheetField)
                    .stroke(Constants.Colors.sheetFieldStroke)
            }
    }

}
