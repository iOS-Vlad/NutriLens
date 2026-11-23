//
//  RegistrationView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 23.11.2026.
//

import SwiftUI

struct RegistrationView: View {
    
    @StateObject private var viewModel = RegistrationViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            backgroundView
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    backButtonSection
                        .padding(.top, 12)
                    headerSection
                    formSection
                    actionsSection
                        .padding(.top, 8)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            
            if viewModel.isLoading {
                loadingOverlay
            }
        }
        .alert(L10n.Authorization.Warning.Registration.alert, isPresented: $viewModel.errorMessage.isNotNil()) {
            Button(L10n.Authorization.Name.Button.alert, role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onChange(of: viewModel.isRegistrationSuccess) { isSuccess in
            if isSuccess {
                dismiss()
            }
        }
    }
    
    private var backgroundView: some View {
        Color.bgPrimary
            .ignoresSafeArea()
            .onTapGesture {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
    }
    
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
            ProgressView()
                .tint(.white)
                .scaleEffect(1.3)
        }
    }
    
    private var backButtonSection: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "chevron.left")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.textPrimary)
                .frame(width: 40, height: 40)
                .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(L10n.Authorization.Title.registration)
                .font(.displayBold(of: 30))
                .foregroundStyle(.textPrimary)
                .tracking(-0.3)
            
            Text(L10n.Authorization.Subtitle.registration)
                .font(.appMedium(of: 16))
                .foregroundStyle(.textSecondary)
        }
    }
    
    private var formSection: some View {
        VStack(spacing: 16) {
            CustomSectionTextField(
                bindingValue: $viewModel.nameText,
                textSection: L10n.Authorization.Name.textfield,
                textFieldValue: L10n.Authorization.Name.Textfield.placeholder,
                leftIcon: "person",
                borderColor: viewModel.nameText.isEmpty ? Color.gray.opacity(0.2) : Color(.brandPrimary)
            )
            
            CustomSectionTextField(
                bindingValue: $viewModel.emailText,
                textSection: L10n.Authorization.Email.textfield,
                textFieldValue: L10n.Authorization.Placeholder.Textfield.email,
                leftIcon: "envelope",
                borderColor: viewModel.emailText.isEmpty
                ? Color.gray.opacity(0.2)
                : (viewModel.isEmailValid ? Color(.brandPrimary) : .stateError)
            )
            
            VStack(alignment: .leading, spacing: 8) {
                CustomSectionTextFieldPassword(
                    bindingValue: $viewModel.passwordText,
                    secureValue: $viewModel.isSecurePassword,
                    textSection: L10n.Authorization.Password.textfield,
                    textFieldValue: L10n.Authorization.Registration.Placeholder.Textfield.password,
                    leftIcon: "lock",
                    borderColor: viewModel.passwordText.isEmpty
                    ? .clear
                    : (viewModel.isPasswordValid ? Color(.brandPrimary) : .stateError)
                )
                
                HStack(spacing: 16) {
                    passwordRequirementBadge(
                        text: L10n.Authorization.Registration.Password.Check.textfield1,
                        isMet: viewModel.isPasswordLengthValid
                    )
                    passwordRequirementBadge(
                        text: L10n.Authorization.Registration.Password.Check.textfield2,
                        isMet: viewModel.hasPasswordDigit
                    )
                }
                .padding(.leading, 4)
            }
            
            VStack(alignment: .leading, spacing: 6) {
                CustomSectionTextFieldPassword(
                    bindingValue: $viewModel.confirmPasswordText,
                    secureValue: $viewModel.isSecureConfirmPassword,
                    textSection: L10n.Authorization.Registration.Password.repeat,
                    textFieldValue: L10n.Authorization.Registration.Password.repeat,
                    leftIcon: "lock",
                    borderColor: viewModel.showPasswordMismatchError
                    ? .stateError
                    : (viewModel.doPasswordsMatch ? Color(.brandPrimary) : .clear)
                )
                
                if viewModel.showPasswordMismatchError {
                    Text(L10n.Authorization.Password.warning)
                        .font(.appSemiBold(of: 12))
                        .foregroundStyle(.stateError)
                        .padding(.leading, 4)
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.passwordText)
        .animation(.easeInOut(duration: 0.2), value: viewModel.confirmPasswordText)
    }
    
    private func passwordRequirementBadge(text: String, isMet: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: isMet ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 13))
            Text(text)
                .font(.appMedium(of: 13))
        }
        .foregroundStyle(isMet ? Color(.brandPrimary) : Color(.textSecondary))
    }
    
    private var actionsSection: some View {
        VStack(spacing: 16) {
            ButtonView(
                title: L10n.Authorization.Registration.Button.title,
                colorButton: viewModel.isFormValid ? .brandPrimary : .brandPrimary.opacity(0.5),
                colorTitle: .textOnPrimary,
                fontStyle: .appBold(of: 16),
                action: { viewModel.signUp() }
            )
            
            Text(L10n.Authorization.Onboarding.disclaimer)
                .font(.appMedium(of: 12))
                .foregroundStyle(.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
                .tracking(0.2)
        }
    }
}

#Preview {
    RegistrationView()
}

