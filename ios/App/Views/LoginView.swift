//
//  LoginView.swift
//  Orbit
//
//  Created by Anatoli Monsalve on 11/25/26.
//

import SwiftUI

struct LoginView: View {

    // MARK: - Properties

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var viewModel = ViewModel()
    @State private var isTurning = false
    @FocusState private var focusedField: Field?

    // MARK: - Constants

    private let title = "orbit"
    private let tagline = "keep your people in orbit"
    private let submittingTitle = "connecting…"
    private let haloAngle: Double = 45.95

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Padding.section) {
            Spacer()

            planet
                .entrance()

            titleBlock
                .entrance(step: 1)

            fields
                .entrance(step: 2)

            submitButton
                .entrance(step: 3)

            errorText

            Spacer()

            switchButton
                .entrance(step: 4)
        }
        .padding(.horizontal, Constants.Padding.section)
        .screenBackground()
        .sensoryFeedback(.error, trigger: viewModel.errorMessage) { _, message in
            message != nil
        }
        .onAppear {
            isTurning = !reduceMotion
        }
    }

    private var planet: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Constants.Colors.youGlow, .clear],
                        center: .center,
                        startRadius: Constants.Sizes.youSphere / 2,
                        endRadius: Constants.Sizes.youGlow / 2
                    )
                )
                .frame(width: Constants.Sizes.youGlow, height: Constants.Sizes.youGlow)

            Circle()
                .fill(Constants.Colors.sphereTop.shadow(.inner(color: Constants.Colors.youHighlight, radius: Constants.Padding.stackSpacing)))
                .frame(width: Constants.Sizes.youSphere, height: Constants.Sizes.youSphere)

            Image("you-halo")
                .resizable()
                .frame(width: Constants.Sizes.youHalo, height: Constants.Sizes.youHalo)
                .rotationEffect(.degrees(haloAngle + (isTurning ? 360 : 0)))
                .animation(isTurning ? Constants.Motion.ringSpin : nil, value: isTurning)
        }
        .frame(height: Constants.Sizes.youHalo)
    }

    private var titleBlock: some View {
        VStack(spacing: Constants.Padding.planetLabel) {
            Text(title)
                .font(Constants.Fonts.display)
                .foregroundStyle(Constants.Colors.textPrimary)

            Text(tagline)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.textSecondary)
        }
    }

    private var fields: some View {
        VStack(spacing: Constants.Padding.stackSpacing) {
            if viewModel.mode == .register {
                field(.name) {
                    TextField("name", text: $viewModel.name)
                        .textContentType(.name)
                }
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            field(.username) {
                TextField("username", text: $viewModel.username)
                    .textContentType(.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            field(.password) {
                SecureField("password", text: $viewModel.password)
                    .textContentType(viewModel.mode == .login ? .password : .newPassword)
            }
        }
        .motion(Constants.Motion.select, value: viewModel.mode)
    }

    private var submitButton: some View {
        GlowButton(
            title: viewModel.isSubmitting ? submittingTitle : viewModel.submitTitle,
            isEnabled: viewModel.canSubmit,
            isFilled: true
        ) {
            Task { await viewModel.submit() }
        }
    }

    @ViewBuilder
    private var errorText: some View {
        if let errorMessage = viewModel.errorMessage {
            Text(errorMessage)
                .font(Constants.Fonts.caption)
                .foregroundStyle(Constants.Colors.error)
                .multilineTextAlignment(.center)
                .keyframeAnimator(initialValue: CGFloat(0), trigger: errorMessage) { content, shake in
                    content
                        .offset(x: shake)
                } keyframes: { _ in
                    KeyframeTrack {
                        CubicKeyframe(-Constants.Motion.shake, duration: 0.07)
                        CubicKeyframe(Constants.Motion.shake, duration: 0.07)
                        CubicKeyframe(-Constants.Motion.shake / 2, duration: 0.07)
                        CubicKeyframe(0, duration: 0.07)
                    }
                }
        }
    }

    private var switchButton: some View {
        Button(viewModel.switchTitle) {
            withAnimation(Constants.Motion.select) {
                viewModel.switchMode()
            }
        }
        .font(Constants.Fonts.body)
        .foregroundStyle(Constants.Colors.accent)
        .buttonStyle(PressButtonStyle())
        .padding(.bottom, Constants.Padding.stackSpacing)
    }

    // MARK: - Supporting

    private func field(_ field: Field, @ViewBuilder _ content: () -> some View) -> some View {
        content()
            .focused($focusedField, equals: field)
            .font(Constants.Fonts.body)
            .foregroundStyle(Constants.Colors.textPrimary)
            .padding(Constants.Padding.screenHorizontal)
            .background(Constants.Colors.field, in: RoundedRectangle(cornerRadius: Constants.Radius.sheetField))
            .overlay {
                RoundedRectangle(cornerRadius: Constants.Radius.sheetField)
                    .stroke(Constants.Colors.sheetFieldStroke)
            }
            .contentShape(RoundedRectangle(cornerRadius: Constants.Radius.sheetField))
            .onTapGesture {
                focusedField = field
            }
    }

}

extension LoginView {

    enum Field {

        case name
        case username
        case password

    }

}

#Preview {
    LoginView()
}
