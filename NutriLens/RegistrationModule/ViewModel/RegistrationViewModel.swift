//
//  RegistrationViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 23.11.2026.
//

import SwiftUI
import Combine

@MainActor
final class RegistrationViewModel: ObservableObject {
    
    private let firebaseManager: FirebaseManagerProtocol
    init(firebaseManager: FirebaseManagerProtocol? = nil) {
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
    }
    
    @Published var nameText: String = ""
    @Published var emailText: String = ""
    @Published var passwordText: String = ""
    @Published var confirmPasswordText: String = ""
    @Published var isSecurePassword = true
    @Published var isSecureConfirmPassword = true
    @Published var isRegistrationSuccess = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    var isNameValid: Bool {
        !nameText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var isEmailValid: Bool {
        let trimmedEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedEmail.isEmpty &&
        trimmedEmail.contains("@") &&
        trimmedEmail.contains(".")
    }
    
    var isPasswordLengthValid: Bool {
        passwordText.count >= 8
    }
    
    var hasPasswordDigit: Bool {
        passwordText.rangeOfCharacter(from: .decimalDigits) != nil
    }
    
    var isPasswordValid: Bool {
        isPasswordLengthValid && hasPasswordDigit
    }
    
    var doPasswordsMatch: Bool {
        !confirmPasswordText.isEmpty && passwordText == confirmPasswordText
    }
    
    var showPasswordMismatchError: Bool {
        !confirmPasswordText.isEmpty && passwordText != confirmPasswordText
    }
    
    var isFormValid: Bool {
        isNameValid && isEmailValid && isPasswordValid && doPasswordsMatch
    }
    
    func signUp() {
        guard isFormValid else {
            if !doPasswordsMatch {
                errorMessage = L10n.Authorization.Password.warning
            } else {
                errorMessage = L10n.Authorization.Warning.textfield
            }
            return
        }
        let cleanName = nameText.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                try await self.firebaseManager.signUpWithEmail(
                    name: cleanName,
                    email: cleanEmail,
                    password: self.passwordText
                )
                isRegistrationSuccess = true
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
    
    var nameBorderColor: Color {
        nameText.isEmpty ? Color.gray.opacity(0.2) : Color(.brandPrimary)
    }
    
    var emailBorderColor: Color {
        guard !emailText.isEmpty else { return Color.gray.opacity(0.2) }
        return isEmailValid ? Color(.brandPrimary) : .stateError
    }
    
    var passwordBorderColor: Color {
        guard !passwordText.isEmpty else { return .clear }
        return isPasswordValid ? Color(.brandPrimary) : .stateError
    }
    
    var confirmPasswordBorderColor: Color {
        if showPasswordMismatchError { return .stateError }
        return doPasswordsMatch ? Color(.brandPrimary) : .clear
    }
}
