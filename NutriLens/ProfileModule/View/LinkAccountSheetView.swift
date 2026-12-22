//
//  LinkAccountSheetView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.12.2026.
//

import SwiftUI

struct LinkAccountSheetView: View {
    
    @Environment(\.dismiss) private var dismiss
    let diaryDaysCount: Int
    let onAccountLinked: () -> Void
    
    @State private var showEmailForm = false
    @State private var nameText = ""
    @State private var emailText = ""
    @State private var passwordText = ""
    
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            shieldHeaderSection
            
            if showEmailForm {
                emailLinkFormSection
            } else {
                providerButtonsSection
            }
            laterButtonSection
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 16)
        .alert("Ошибка привязки", isPresented: $errorMessage.isNotNil()) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "")
        }
    }
    
    private var shieldHeaderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(.brandPrimary).opacity(0.12))
                    .frame(width: 48, height: 48)
                
                Image(systemName: "shield")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color(.brandPrimary))
            }
            Text("Сохраните прогресс")
                .font(.displayBold(of: 24))
                .foregroundStyle(.textPrimary)
            Text(LocalizedStringKey("Все записи гостя — **\(daysCountText)** дневника, вес и избранное — привяжутся к аккаунту. Ничего не потеряется."))
                .font(.appMedium(of: 14))
                .foregroundStyle(.textSecondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
    
    private var providerButtonsSection: some View {
        VStack(spacing: 12) {
            Button {
                Task { await handleGoogleLink() }
            } label: {
                HStack(spacing: 10) {
                    Image(.iconGoogle)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                    
                    Text("Продолжить с Google")
                        .font(.appBold(of: 15))
                        .foregroundStyle(.textPrimary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.gray.opacity(0.25), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .disabled(isLoading)
            
            Button {
                Task { await handleGitHubLink() }
            } label: {
                HStack(spacing: 10) {
                    Image(.iconGithub)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                    
                    Text("Продолжить с GitHub")
                        .font(.appBold(of: 15))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color(red: 0.08, green: 0.11, blue: 0.09), in: RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .disabled(isLoading)
            
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showEmailForm = true
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "envelope")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.textPrimary)
                    Text("Email и пароль")
                        .font(.appBold(of: 15))
                        .foregroundStyle(.textPrimary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 16))
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.gray.opacity(0.25), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .disabled(isLoading)
        }
    }
    
    private var emailLinkFormSection: some View {
        VStack(spacing: 10) {
            TextField("Ваше имя", text: $nameText)
                .font(.appMedium(of: 15))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 14))
            
            TextField("Email", text: $emailText)
                .font(.appMedium(of: 15))
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 14))
            
            SecureField("Пароль (минимум 6 символов)", text: $passwordText)
                .font(.appMedium(of: 15))
                .padding(.horizontal, 14)
                .frame(height: 46)
                .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 14))
            
            Button {
                Task { await handleEmailLink() }
            } label: {
                Group {
                    if isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text("Привязать аккаунт")
                            .font(.appBold(of: 15))
                            .foregroundStyle(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(isEmailFormValid ? Color(.brandPrimary) : Color.gray.opacity(0.35), in: RoundedRectangle(cornerRadius: 16))
            }
            .buttonStyle(.plain)
            .disabled(!isEmailFormValid || isLoading)
            .padding(.top, 4)
        }
    }
    
    private var laterButtonSection: some View {
        Button {
            dismiss()
        } label: {
            Text("Позже")
                .font(.appSemiBold(of: 15))
                .foregroundStyle(.textTertiary)
                .frame(maxWidth: .infinity)
                .frame(height: 36)
        }
        .buttonStyle(.plain)
    }
    
    private var isEmailFormValid: Bool {
        !nameText.trimmingCharacters(in: .whitespaces).isEmpty &&
        emailText.contains("@") &&
        passwordText.count >= 6
    }
    
    private var daysCountText: String {
        let count = max(1, diaryDaysCount)
        let mod10 = count % 10
        let mod100 = count % 100
        if mod10 == 1 && mod100 != 11 { return "\(count) день" }
        if (2...4).contains(mod10) && !(12...14).contains(mod100) { return "\(count) дня" }
        return "\(count) дней"
    }
    
    private func handleGoogleLink() async {
        isLoading = true
        do {
            try await FirebaseManager.shared.linkAnonymousWithGoogle()
            onAccountLinked()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    private func handleGitHubLink() async {
        isLoading = true
        do {
            try await FirebaseManager.shared.linkAnonymousWithGitHub()
            onAccountLinked()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    private func handleEmailLink() async {
        isLoading = true
        do {
            try await FirebaseManager.shared.linkAnonymousWithEmail(
                name: nameText,
                email: emailText.trimmingCharacters(in: .whitespaces),
                password: passwordText
            )
            onAccountLinked()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}


