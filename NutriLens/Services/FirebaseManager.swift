//
//  FirebaseManager.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.11.2026.
//

import Foundation
import FirebaseCore
import FirebaseAuth
import GoogleSignIn

protocol FirebaseManagerProtocol {
    func signInAnonymously() async throws
    func signInWithEmail(email: String, password: String) async throws
    func signUpWithEmail(name: String, email: String, password: String) async throws
    func signInWithGoogle() async throws
    func signInWithGitHub() async throws
}

@MainActor
final class FirebaseManager: FirebaseManagerProtocol {
    
    static let shared = FirebaseManager()
    private init() {}
    
    //MARK: - Authentication -
    func signInAnonymously() async throws {
        let authResult = try await Auth.auth().signInAnonymously()
        print("Успешный гостевой вход. UID пользователя: \(authResult.user.uid)")
    }
    
    func signInWithEmail(email: String, password: String) async throws {
        let authResult = try await Auth.auth().signIn(withEmail: email, password: password)
        print("Успешный вход по Email. UID: \(authResult.user.uid)")
    }
    
    func signUpWithEmail(name: String, email: String, password: String) async throws {
        let authResult = try await Auth.auth().createUser(withEmail: email, password: password)
        let changeRequest = authResult.user.createProfileChangeRequest()
        changeRequest.displayName = name
        try await changeRequest.commitChanges()
        
        try Auth.auth().signOut()
    }
    
    func signInWithGoogle() async throws {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw URLError(.badURL)
        }
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        guard let rootVC = await getRootViewController() else {
            throw URLError(.cannotFindHost)
        }
        let signInResult = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
        guard let idToken = signInResult.user.idToken?.tokenString else {
            throw URLError(.badServerResponse)
        }
        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: signInResult.user.accessToken.tokenString)
        let result = try await Auth.auth().signIn(with: credential)
        print("Успешный вход через Google. UID: \(result.user.uid)")
    }
    
    func signInWithGitHub() async throws {
        let provider = OAuthProvider(providerID: "github.com")
        provider.scopes = ["user:email"]
        let authResult = try await Auth.auth().signIn(with: provider, uiDelegate: nil)
        print("Успешный вход через GitHub. UID: \(authResult.user.uid)")
    }
    
    //MARK: - Private Helpers -
    private func getRootViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            return nil
        }
        var topController = rootViewController
        while let presented = topController.presentedViewController {
            topController = presented
        }
        return topController
    }
}
