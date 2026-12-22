//
//  PasswordResetViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 23.11.2026.
//

import SwiftUI
import Combine

@MainActor
final class PasswordResetViewModel: ObservableObject {
    
    private let firebaseManager: FirebaseManagerProtocol
    init(firebaseManager: FirebaseManagerProtocol? = nil) {
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
    }
    
    @Published var emailText: String = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isEmailSent = false
    @Published var secondsRemaining = 45
    private var timerTask: Task<Void, Never>?
    
    var formattedTimer: String {
        let minutes = secondsRemaining / 60
        let seconds = secondsRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var canResend: Bool {
        secondsRemaining == 0
    }
    
    func startResendTimer() {
        timerTask?.cancel()
        secondsRemaining = 45
        timerTask = Task {
            while secondsRemaining > 0 && !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if !Task.isCancelled && secondsRemaining > 0 {
                    secondsRemaining -= 1
                }
            }
        }
    }
    
    deinit {
        timerTask?.cancel()
    }
    
    var isEmailValid: Bool {
        let trimmedEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedEmail.isEmpty &&
        trimmedEmail.contains("@") &&
        trimmedEmail.contains(".")
    }
    
    var emailBorderColor: Color {
        if emailText.isEmpty {
            return Color.gray.opacity(0.2)
        }
        return isEmailValid ? Color(.brandPrimary) : .stateError
    }
    
    func sendResetPassword() {
        guard isEmailValid else {
            errorMessage = L10n.Authorization.Warning.Textfield.email
            return
        }
        let cleanEmail = emailText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                try await self.firebaseManager.resetPassword(email: cleanEmail)
                isEmailSent = true
                startResendTimer()
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

