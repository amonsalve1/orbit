//
//  LoginView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct LoginView: View {

    // MARK: - Properties

    @State private var viewModel = ViewModel()

    // MARK: - Constants

    private let title = "orbit"

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.stackSpacing) {
            titleText
            fields
            submitButton
            errorText

            Spacer()

            switchButton
        }
        .padding(.horizontal, Constants.Padding.screenHorizontal)
        .padding(.top, Constants.Padding.screenTop)
        .background(Constants.Colors.background)
    }

    private var titleText: some View {
        Text(title)
            .font(Constants.Fonts.title)
            .foregroundStyle(Constants.Colors.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var fields: some View {
        VStack(spacing: Constants.Padding.stackSpacing) {
            if viewModel.mode == .register {
                TextField("name", text: $viewModel.name)
                    .textContentType(.name)
            }

            TextField("username", text: $viewModel.username)
                .textContentType(.username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            SecureField("password", text: $viewModel.password)
                .textContentType(viewModel.mode == .login ? .password : .newPassword)
        }
        .font(Constants.Fonts.body)
        .textFieldStyle(.roundedBorder)
    }

    private var submitButton: some View {
        Button {
            Task { await viewModel.submit() }
        } label: {
            submitLabel
                .frame(maxWidth: .infinity)
        }
        .font(Constants.Fonts.headline)
        .tint(Constants.Colors.accent)
        .buttonStyle(.borderedProminent)
        .disabled(!viewModel.canSubmit)
    }

    @ViewBuilder
    private var submitLabel: some View {
        if viewModel.isSubmitting {
            ProgressView()
        } else {
            Text(viewModel.submitTitle)
        }
    }

    @ViewBuilder
    private var errorText: some View {
        if let errorMessage = viewModel.errorMessage {
            Text(errorMessage)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.error)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var switchButton: some View {
        Button(viewModel.switchTitle, action: viewModel.switchMode)
            .font(Constants.Fonts.body)
            .tint(Constants.Colors.accent)
            .padding(.bottom, Constants.Padding.stackSpacing)
    }

}

#Preview {
    LoginView()
}
