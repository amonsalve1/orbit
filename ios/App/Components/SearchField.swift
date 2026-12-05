//
//  SearchField.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 12/4/26.
//

import SwiftUI

struct SearchField: View {

    // MARK: - Properties

    let prompt: String

    @Binding var text: String

    // MARK: - UI

    var body: some View {
        HStack {
            TextField(prompt, text: $text)
                .font(Constants.Fonts.body)
                .foregroundStyle(Constants.Colors.textPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            Image(systemName: "magnifyingglass")
                .foregroundStyle(Constants.Colors.textSecondary)
        }
        .padding(Constants.Padding.screenHorizontal)
        .background(Constants.Colors.field, in: RoundedRectangle(cornerRadius: Constants.Radius.field))
        .overlay {
            RoundedRectangle(cornerRadius: Constants.Radius.field)
                .stroke(Constants.Colors.fieldStroke, lineWidth: Constants.Stroke.hairline)
        }
    }

}
