//
//  AuthorizationViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 14.11.2026.
//

import SwiftUI
import Combine

@MainActor
final class AuthorizationViewModel: ObservableObject {
    @AppStorage("onboardingCondition") var onboardingCondition: OnboardingCondition = .onboardingView
    
    private let firebaseManager: FirebaseManagerProtocol
    init(firebaseManager: FirebaseManagerProtocol? = nil) {
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
    }
    
    @Published var isAuthenticated = false
    @Published var errorMessage: String?
    @Published var isLoading = false
    @Published var isSecurePassword = false
    @Published var isLoginFailed = false
    @Published var emailText: String = "" {
        didSet { isLoginFailed = false }
    }
    @Published var passwordText: String = "" {
        didSet { isLoginFailed = false }
    }
    
    var isFormValid: Bool {
        isEmailValid && passwordText.count >= 8
    }
    
    //MARK: - Border Colors Validation -
    var isEmailValid: Bool {
        let trimmedEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedEmail.isEmpty && trimmedEmail.contains("@") && trimmedEmail.contains(".")
    }

    var emailBorderColor: Color {
        if emailText.isEmpty {
            return Color.gray.opacity(0.25)
        }
        return isEmailValid ? Color(.brandPrimary) : .red
    }

    var passwordBorderColor: Color {
        isLoginFailed ? .red : .clear
    }

    func signInAsGuest() {
        performAuthAction {
            try await self.firebaseManager.signInAnonymously()
        }
    }
    
    func signInWithEmail() {
        guard isFormValid else {
            isLoginFailed = true
            errorMessage = L10n.Authorization.Error.invalidform
            return
        }
        let cleanEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
        performAuthAction(isEmailLogin: true) {
            try await self.firebaseManager.signInWithEmail(email: cleanEmail, password: self.passwordText)
        }
    }
    
    func signInWithGoogle() {
        performAuthAction {
            try await self.firebaseManager.signInWithGoogle()
        }
    }
    
    func signInWithGitHub() {
        performAuthAction {
            try await self.firebaseManager.signInWithGitHub()
        }
    }
    
    private func performAuthAction(isEmailLogin: Bool = false, _ action: @escaping () async throws -> Void) {
        isLoading = true
        errorMessage = nil
        if isEmailLogin { isLoginFailed = false }
        Task {
            do {
                try await action()
                
                let hasProfile = (try? await firebaseManager.hasUserProfile()) ?? false
                onboardingCondition = hasProfile ? .tabbarView : .questionnaireView
                
                isAuthenticated = true
            } catch {
                if isEmailLogin { isLoginFailed = true }
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

