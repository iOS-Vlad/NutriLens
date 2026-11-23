//
//  AuthorizationView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 14.11.2026.
//

import SwiftUI

struct AuthorizationView: View {
    
    @StateObject var viewModel = AuthorizationViewModel()
    @State private var showForgotPassword = false
    @State private var showRegistration = false
    
    var body: some View {
        applyNavigation(to: mainContent)
    }
    
    private var mainContent: some View {
        ZStack {
            backgroundView
            
            VStack(alignment: .leading, spacing: 20) {
                header
                    .padding(.top, 24)
                    .padding(.bottom, 12)
                formSection
                actionsSection
                Spacer()
                footerSection
            }
            .padding(.horizontal, 16)
            
            if viewModel.isLoading {
                loadingOverlay
            }
        }
    }
    
    @ViewBuilder
    private func applyNavigation<Content: View>(to content: Content) -> some View {
        content
            .sheet(isPresented: $showForgotPassword) {
                PasswordResetView()
            }
            .fullScreenCover(isPresented: $showRegistration) {
                RegistrationView()
            }
            .fullScreenCover(isPresented: $viewModel.isAuthenticated) {
                TabBarView()
            }
            .alert(L10n.Authorization.Name.alert, isPresented: $viewModel.errorMessage.isNotNil()) {
                Button(L10n.Authorization.Name.Button.alert, role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "")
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
    
    private var header: some View {
        VStack(alignment: .leading) {
            Image(.logoMark)
                .resizable()
                .scaledToFit()
                .frame(width: 70, height: 70, alignment: .leading)
            Text(L10n.Authorization.Title.login)
                .font(.displayBold(of: 30))
                .foregroundStyle(.textPrimary)
                .tracking(-0.3)
            Text(L10n.Authorization.subtitle)
                .font(.appMedium(of: 16))
                .foregroundStyle(.textSecondary)
        }
    }
    
    private var formSection: some View {
        VStack(spacing: 20) {
            CustomSectionTextField(
                bindingValue: $viewModel.emailText,
                textSection: L10n.Authorization.Email.textfield,
                textFieldValue: L10n.Authorization.Placeholder.Textfield.email,
                leftIcon: "envelope",
                borderColor: viewModel.emailBorderColor
            )
            
            VStack(alignment: .trailing, spacing: 8) {
                CustomSectionTextFieldPassword(
                    bindingValue: $viewModel.passwordText,
                    secureValue: $viewModel.isSecurePassword,
                    textSection: L10n.Authorization.Password.textfield,
                    textFieldValue: L10n.Authorization.Placeholder.Textfield.password,
                    leftIcon: "lock",
                    borderColor: viewModel.passwordBorderColor
                )
                
                Button {
                    showForgotPassword = true
                } label: {
                    Text(L10n.Authorization.Password.Login.textfield)
                        .font(.appBold(of: 14))
                        .foregroundStyle(Color(.brandPrimary))
                }
            }
        }
    }
    
    private var actionsSection: some View {
        VStack(spacing: 16) {
            ButtonView(
                title: L10n.Authorization.Button.title,
                colorButton: .brandPrimary,
                colorTitle: .white,
                fontStyle: .appBold(of: 16),
                action: { viewModel.signInWithEmail() }
            )
            dividerView
            
            VStack(spacing: 12) {
                ButtonView(
                    title: L10n.Authorization.Login.Method.google,
                    colorButton: .bgSurface,
                    colorTitle: .textPrimary,
                    fontStyle: .appBold(of: 16),
                    action: { viewModel.signInWithGoogle() },
                    iconButton: .iconGoogle,
                    borderColor: .gray.opacity(0.3)
                )
                ButtonView(
                    title: L10n.Authorization.Login.Method.github,
                    colorButton: .textPrimary,
                    colorTitle: .white,
                    fontStyle: .appBold(of: 16),
                    action: { viewModel.signInWithGitHub() },
                    iconButton: .iconGithub,
                    colorButtonIcon: .white
                )
                Button {
                    viewModel.signInAsGuest()
                } label: {
                    Text(L10n.Authorization.Login.Method.guest)
                        .font(.appBold(of: 16))
                        .foregroundStyle(.brandPrimary)
                }
                .padding(.top, 4)
            }
        }
    }
    
    private var footerSection: some View {
        HStack(spacing: 4) {
            Text(L10n.Authorization.Account.registration)
                .font(.appMedium(of: 14))
                .foregroundStyle(.textSecondary)
            
            Button {
                showRegistration = true
            } label: {
                Text(L10n.Authorization.Registration.Button.title)
                    .font(.appBold(of: 14))
                    .foregroundStyle(.brandPrimary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 8)
    }
    
    private var dividerView: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(Color.gray.opacity(0.25))
                .frame(height: 1)
            
            Text(L10n.Authorization.Login.method)
                .font(.appSemiBold(of: 12))
                .foregroundStyle(.textTertiary)
                .tracking(0.2)
            
            Rectangle()
                .fill(Color.gray.opacity(0.25))
                .frame(height: 1)
        }
    }
}

#Preview {
    AuthorizationView()
}

