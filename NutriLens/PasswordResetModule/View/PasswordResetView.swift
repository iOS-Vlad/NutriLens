//
//  PasswordResetView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 21.11.2026.
//

import SwiftUI

struct PasswordResetView: View {
    
    @StateObject private var viewModel = PasswordResetViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        applyAlerts(to: ZStack {
            backgroundView
            
            if viewModel.isEmailSent {
                emailSentContent
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            } else {
                resetFormContent
                    .transition(.opacity)
            }
            if viewModel.isLoading {
                loadingOverlay
            }
        }
            .animation(.easeInOut(duration: 0.3), value: viewModel.isEmailSent))
    }
    
    private var resetFormContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            backButtonSection
                .padding(.top, 12)
            headerSection
            formSection
                .padding(.top, 4)
            actionsSection
            Spacer()
        }
        .padding(.horizontal, 16)
    }
    
    private var emailSentContent: some View {
        VStack(spacing: 20) {
            Spacer()
            sentInfoSection
            Spacer()
            sentActionsSection
        }
        .padding(.horizontal, 16)
    }
    
    private var sentInfoSection: some View {
        VStack(spacing: 16) {
            Image(symbol: .envelope)
                .font(.system(size: 36, weight: .medium))
                .foregroundStyle(Color(.brandPrimary))
                .frame(width: 96, height: 96)
                .background(Color(.brandPrimary).opacity(0.12), in: Circle())
                .padding(.bottom, 4)
            Text(L10n.Authorization.Title.sentcontent)
                .font(.displayBold(of: 28))
                .foregroundStyle(.textPrimary)
            sentSubtitleView
        }
    }
    
    private var sentSubtitleView: some View {
        VStack(spacing: 4) {
            (Text(L10n.Authorization.Subtitle.sentcontent1)
                .font(.appMedium(of: 15))
                .foregroundColor(.textSecondary)
             + Text(viewModel.emailText.trimmingCharacters(in: .whitespacesAndNewlines))
                .font(.appBold(of: 15))
                .foregroundColor(.textPrimary)
             + Text(L10n.Authorization.dot)
                .font(.appMedium(of: 15))
                .foregroundColor(.textSecondary))
            
            Text(L10n.Authorization.Subtitle.sentcontent2)
                .font(.appMedium(of: 15))
                .foregroundStyle(.textSecondary)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 16)
    }
    
    private var sentActionsSection: some View {
        VStack(spacing: 16) {
            ButtonView(
                title: L10n.Authorization.Title.Button.sentcontent,
                colorButton: .brandPrimary,
                colorTitle: .white,
                fontStyle: .appBold(of: 16),
                action: { dismiss() }
            )
            
            if viewModel.canResend {
                Button {
                    viewModel.sendResetPassword()
                } label: {
                    Text(L10n.Authorization.Title.Button.Sendagain.sentcontent)
                        .font(.appBold(of: 14))
                        .foregroundStyle(Color(.brandPrimary))
                }
            } else {
                Text(L10n.Authorization.Title.Button.Timer.sentcontent(viewModel.formattedTimer))
                    .font(.appMedium(of: 14))
                    .foregroundStyle(.textSecondary)
                    .monospacedDigit()
            }
        }
        .padding(.bottom, 16)
    }
    
    @ViewBuilder
    private func applyAlerts<Content: View>(to content: Content) -> some View {
        content
            .alert(L10n.Authorization.Reset.Name.alert, isPresented: $viewModel.errorMessage.isNotNil()) {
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
    
    private var backButtonSection: some View {
        Button {
            dismiss()
        } label: {
            Image(symbol: .chevronLeft)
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
        VStack(alignment: .leading, spacing: 12) {
            Image(symbol: .lock)
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(Color(.brandPrimary))
                .frame(width: 56, height: 56)
                .background(
                    Color(.brandPrimary).opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 16)
                )
            
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.Authorization.Title.reset)
                    .font(.displayBold(of: 30))
                    .foregroundStyle(.textPrimary)
                    .tracking(-0.3)
                Text(L10n.Authorization.Subtitle.reset)
                    .font(.appMedium(of: 16))
                    .foregroundStyle(.textSecondary)
                    .lineSpacing(2)
            }
        }
    }
    
    private var formSection: some View {
        CustomSectionTextField(
            bindingValue: $viewModel.emailText,
            textSection: L10n.Authorization.Email.textfield,
            textFieldValue: L10n.Authorization.Placeholder.Textfield.email,
            leftIcon: .envelope,
            borderColor: viewModel.emailBorderColor
        )
        .animation(.easeInOut(duration: 0.2), value: viewModel.emailText)
    }
    
    private var actionsSection: some View {
        ButtonView(
            title: L10n.Authorization.Reset.Button.title,
            colorButton: viewModel.isEmailValid ? .brandPrimary : .brandPrimary.opacity(0.5),
            colorTitle: .white,
            fontStyle: .appBold(of: 16),
            action: { viewModel.sendResetPassword() }
        )
    }
}

#Preview {
    PasswordResetView()
}


