//
//  FirebaseManager.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.11.2026.
//

import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import FirebaseRemoteConfig
import GoogleSignIn

protocol FirebaseManagerProtocol {
    func signInAnonymously() async throws
    func signInWithEmail(email: String, password: String) async throws
    func signUpWithEmail(name: String, email: String, password: String) async throws
    func signInWithGoogle() async throws
    func signInWithGitHub() async throws
    func resetPassword(email: String) async throws
    func saveUserProfile(_ profile: UserProfile) async throws
    func hasUserProfile() async throws -> Bool
    func fetchUserProfile() async throws -> UserProfile?
    func fetchUserStreak() async throws -> Int
    func fetchDiaryDay(dateKey: String) async throws -> DiaryDay?
    func fetchMealEntries(dateKey: String) async throws -> [MealEntry]
    func fetchDailyTip() async -> [String]
    func addMealEntry(_ entry: MealEntry, dateKey: String) async throws
    func fetchUserAllergens() async throws -> [String]
    func isFavoriteProduct(productId: String) async throws -> Bool
    func toggleFavoriteProduct(_ product: FoodProduct) async throws -> Bool
    func saveCustomProduct(_ product: FoodProduct) async throws
    func deleteMealEntry(_ entry: MealEntry, dateKey: String) async throws
    func updateWaterIntake(waterMl: Int, dateKey: String) async throws
    func fetchDiaryDays(from startDateKey: String) async throws -> [DiaryDay]
    func fetchWeightLogs(limit: Int) async throws -> [WeightLogEntry]
    func saveWeightLog(dateKey: String, weightKg: Double) async throws
    var isAnonymousUser: Bool { get }
    var currentUserEmail: String? { get }
    var currentUserDisplayName: String? { get }
    func fetchFavoritesCount() async throws -> Int
    func fetchCustomProductsCount() async throws -> Int
    func fetchDiaryDaysCount() async throws -> Int
    func linkAnonymousWithEmail(name: String, email: String, password: String) async throws
    func linkAnonymousWithGoogle() async throws
    func linkAnonymousWithGitHub() async throws
    var linkedProviderIDs: [String] { get }
    // Временный
    func signOut() throws
}

@MainActor
final class FirebaseManager: FirebaseManagerProtocol {
    
    static let shared = FirebaseManager()
    private init() {}
    
    var linkedProviderIDs: [String] {
        Auth.auth().currentUser?.providerData.map { $0.providerID } ?? []
    }
    
    //MARK: - Authentication -
    func signInAnonymously() async throws {
        try await Auth.auth().signInAnonymously()
    }
    // Временный
    func signOut() throws {
        try Auth.auth().signOut()
    }
    
    func signInWithEmail(email: String, password: String) async throws {
        try await Auth.auth().signIn(withEmail: email, password: password)
    }
    
    func signUpWithEmail(name: String, email: String, password: String) async throws {
        let authResult = try await Auth.auth().createUser(withEmail: email, password: password)
        let changeRequest = authResult.user.createProfileChangeRequest()
        changeRequest.displayName = name
        try await changeRequest.commitChanges()
        
        try Auth.auth().signOut()
    }
    
    func resetPassword(email: String) async throws {
        let languageCode = Locale.current.language.languageCode?.identifier ?? "en"
        Auth.auth().languageCode = languageCode
        try await Auth.auth().sendPasswordReset(withEmail: email)
    }
    
    func signInWithGoogle() async throws {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw URLError(.badURL)
        }
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
        guard let rootVC = getRootViewController() else {
            throw URLError(.cannotFindHost)
        }
        let signInResult = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
        guard let idToken = signInResult.user.idToken?.tokenString else {
            throw URLError(.badServerResponse)
        }
        let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: signInResult.user.accessToken.tokenString)
        try await Auth.auth().signIn(with: credential)
    }
    
    func signInWithGitHub() async throws {
        let provider = OAuthProvider(providerID: "github.com")
        provider.scopes = ["user:email"]
        try await Auth.auth().signIn(with: provider, uiDelegate: nil)
    }
    
    func saveUserProfile(_ profile: UserProfile) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        try Firestore.firestore()
            .collection("users")
            .document(uid)
            .setData(from: profile)
    }
    
    func hasUserProfile() async throws -> Bool {
        guard let uid = Auth.auth().currentUser?.uid else {
            return false
        }
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .getDocument()
        return snapshot.exists
    }
    
    func fetchUserProfile() async throws -> UserProfile? {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .getDocument()
        
        guard snapshot.exists else { return nil }
        return try? snapshot.data(as: UserProfile.self)
    }
    
    func fetchUserStreak() async throws -> Int {
        guard let uid = Auth.auth().currentUser?.uid else {
            return 0
        }
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .getDocument()
        
        let stats = snapshot.data()?["stats"] as? [String: Any]
        return stats?["streak"] as? Int ?? 0
    }
    
    func fetchDiaryDay(dateKey: String) async throws -> DiaryDay? {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("diary")
            .document(dateKey)
            .getDocument()
        
        guard snapshot.exists else { return nil }
        return try? snapshot.data(as: DiaryDay.self)
    }
    
    func fetchMealEntries(dateKey: String) async throws -> [MealEntry] {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("diary")
            .document(dateKey)
            .collection("entries")
            .order(by: "createdAt", descending: false)
            .getDocuments()
        
        return try snapshot.documents.compactMap { document in
            try document.data(as: MealEntry.self)
        }
    }
    
    func fetchDailyTip() async -> [String] {
        let remoteConfig = RemoteConfig.remoteConfig()
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 0 // Для тестов поставь 0, перед релизом замени на 3600
        remoteConfig.configSettings = settings
        
        do {
            let status = try await remoteConfig.fetchAndActivate()
            if status == .successFetchedFromRemote || status == .successUsingPreFetchedData {
                let rawJson = remoteConfig.configValue(forKey: "daily_tip").stringValue
                if let data = rawJson.data(using: .utf8),
                   let tips = try? JSONDecoder().decode([String].self, from: data),
                   !tips.isEmpty {
                    return tips
                }
            }
        } catch {
        }
        return []
    }
    
    func addMealEntry(_ entry: MealEntry, dateKey: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(uid)
        let dayRef = userRef.collection("diary").document(dateKey)
        let entryRef = dayRef.collection("entries").document()
        
        try entryRef.setData(from: entry)
        
        try await dayRef.setData([
            "date": dateKey,
            "totals": [
                "kcal": FieldValue.increment(Int64(entry.nutrients.kcal)),
                "protein": FieldValue.increment(entry.nutrients.protein),
                "fat": FieldValue.increment(entry.nutrients.fat),
                "carbs": FieldValue.increment(entry.nutrients.carbs)
            ]
        ], merge: true)
        
        try await updateUserStreak(userRef: userRef)
    }
    
    func deleteMealEntry(_ entry: MealEntry, dateKey: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid,
              let entryId = entry.id else {
            throw URLError(.userAuthenticationRequired)
        }
        
        let db = Firestore.firestore()
        let dayRef = db.collection("users").document(uid).collection("diary").document(dateKey)
        let entryRef = dayRef.collection("entries").document(entryId)
        
        try await entryRef.delete()
        
        try await dayRef.setData([
            "totals": [
                "kcal": FieldValue.increment(Int64(-entry.nutrients.kcal)),
                "protein": FieldValue.increment(-entry.nutrients.protein),
                "fat": FieldValue.increment(-entry.nutrients.fat),
                "carbs": FieldValue.increment(-entry.nutrients.carbs)
            ]
        ], merge: true)
    }
    
    func updateWaterIntake(waterMl: Int, dateKey: String) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        
        let dayRef = Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("diary")
            .document(dateKey)
        
        try await dayRef.setData([
            "date": dateKey,
            "waterMl": max(0, waterMl)
        ], merge: true)
    }
    
    private func updateUserStreak(userRef: DocumentReference) async throws {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        
        let todayKey = formatter.string(from: Date())
        let yesterdayDate = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date()
        let yesterdayKey = formatter.string(from: yesterdayDate)
        
        let snapshot = try await userRef.getDocument()
        let stats = snapshot.data()?["stats"] as? [String: Any]
        let currentStreak = stats?["streak"] as? Int ?? 0
        let lastActiveDate = stats?["lastActiveDate"] as? String
        
        if lastActiveDate == todayKey {
            return
        } else if lastActiveDate == yesterdayKey {
            try await userRef.setData([
                "stats": [
                    "streak": currentStreak + 1,
                    "lastActiveDate": todayKey
                ]
            ], merge: true)
        } else {
            try await userRef.setData([
                "stats": [
                    "streak": 1,
                    "lastActiveDate": todayKey
                ]
            ], merge: true)
        }
    }
    
    func fetchUserAllergens() async throws -> [String] {
        guard let uid = Auth.auth().currentUser?.uid else { return [] }
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .getDocument()
        return snapshot.data()?["allergens"] as? [String] ?? []
    }
    
    func isFavoriteProduct(productId: String) async throws -> Bool {
        guard let uid = Auth.auth().currentUser?.uid else { return false }
        let doc = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("favorites")
            .document(productId)
            .getDocument()
        return doc.exists
    }
    
    func toggleFavoriteProduct(_ product: FoodProduct) async throws -> Bool {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        let favRef = Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("favorites")
            .document(product.id)
        
        let doc = try await favRef.getDocument()
        if doc.exists {
            try await favRef.delete()
            return false
        } else {
            try await favRef.setData([
                "name": product.name,
                "brand": product.brand ?? "",
                "imageURL": product.imageURL ?? "",
                "per100g": [
                    "kcal": product.per100g.kcal,
                    "protein": product.per100g.protein,
                    "fat": product.per100g.fat,
                    "carbs": product.per100g.carbs
                ],
                "addedAt": FieldValue.serverTimestamp()
            ])
            return true
        }
    }
    
    func saveCustomProduct(_ product: FoodProduct) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        let docRef = Firestore.firestore()
            .collection("customProducts")
            .document(product.id)
        
        var data: [String: Any] = [
            "name": product.name,
            "brand": product.brand ?? "",
            "per100g": [
                "kcal": product.per100g.kcal,
                "protein": product.per100g.protein,
                "fat": product.per100g.fat,
                "carbs": product.per100g.carbs
            ],
            "createdBy": uid,
            "createdAt": FieldValue.serverTimestamp()
        ]
        if let barcode = product.barcode, !barcode.isEmpty {
            data["barcode"] = barcode
        }
        try await docRef.setData(data)
    }
    
    func fetchDiaryDays(from startDateKey: String) async throws -> [DiaryDay] {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("diary")
            .whereField("date", isGreaterThanOrEqualTo: startDateKey)
            .order(by: "date", descending: false)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: DiaryDay.self) }
    }
    
    func fetchWeightLogs(limit: Int = 90) async throws -> [WeightLogEntry] {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("weightLogs")
            .order(by: "date", descending: false)
            .limit(toLast: limit)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: WeightLogEntry.self) }
    }
    
    func saveWeightLog(dateKey: String, weightKg: Double) async throws {
        guard let uid = Auth.auth().currentUser?.uid else {
            throw URLError(.userAuthenticationRequired)
        }
        
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(uid)
        let logRef = userRef.collection("weightLogs").document(dateKey)
        
        let roundedWeight = (weightKg * 10).rounded() / 10.0
        
        try await logRef.setData([
            "date": dateKey,
            "weightKg": roundedWeight
        ], merge: true)
        
        try await userRef.setData([
            "currentWeightKg": roundedWeight
        ], merge: true)
    }
    
    var isAnonymousUser: Bool {
        Auth.auth().currentUser?.isAnonymous ?? true
    }
    
    var currentUserEmail: String? {
        Auth.auth().currentUser?.email
    }
    
    var currentUserDisplayName: String? {
        Auth.auth().currentUser?.displayName
    }
    
    func fetchFavoritesCount() async throws -> Int {
        guard let uid = Auth.auth().currentUser?.uid else { return 0 }
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("favorites")
            .getDocuments()
        return snapshot.documents.count
    }
    
    func fetchCustomProductsCount() async throws -> Int {
        guard let uid = Auth.auth().currentUser?.uid else { return 0 }
        let snapshot = try await Firestore.firestore()
            .collection("customProducts")
            .whereField("createdBy", isEqualTo: uid)
            .getDocuments()
        return snapshot.documents.count
    }
    
    func fetchDiaryDaysCount() async throws -> Int {
        guard let uid = Auth.auth().currentUser?.uid else { return 0 }
        let snapshot = try await Firestore.firestore()
            .collection("users")
            .document(uid)
            .collection("diary")
            .getDocuments()
        return snapshot.documents.count
    }
    
    func linkAnonymousWithEmail(name: String, email: String, password: String) async throws {
        guard let currentUser = Auth.auth().currentUser else {
            throw URLError(.userAuthenticationRequired)
        }
        
        let credential = EmailAuthProvider.credential(withEmail: email, password: password)
        let authResult = try await currentUser.link(with: credential)
        
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedName.isEmpty {
            let changeRequest = authResult.user.createProfileChangeRequest()
            changeRequest.displayName = trimmedName
            try await changeRequest.commitChanges()
        }
        
        try await Firestore.firestore()
            .collection("users")
            .document(authResult.user.uid)
            .setData([
                "name": trimmedName,
                "email": email
            ], merge: true)
    }
    
    func linkAnonymousWithGoogle() async throws {
        guard let currentUser = Auth.auth().currentUser,
              let clientID = FirebaseApp.app()?.options.clientID else {
            throw URLError(.userAuthenticationRequired)
        }
        
        guard let windowScene = await UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = await windowScene.windows.first?.rootViewController else {
            throw URLError(.cannotFindHost)
        }
        
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
        guard let idToken = result.user.idToken?.tokenString else {
            throw URLError(.badServerResponse)
        }
        
        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )
        
        let authResult = try await currentUser.link(with: credential)
        
        try await Firestore.firestore()
            .collection("users")
            .document(authResult.user.uid)
            .setData([
                "name": authResult.user.displayName ?? "",
                "email": authResult.user.email ?? ""
            ], merge: true)
    }
    
    func linkAnonymousWithGitHub() async throws {
        guard let currentUser = Auth.auth().currentUser else {
            throw URLError(.userAuthenticationRequired)
        }
        
        let provider = OAuthProvider(providerID: "github.com")
        provider.scopes = ["user:email"]
        
        let credential = try await provider.credential(with: nil)
        let authResult = try await currentUser.link(with: credential)
        
        try await Firestore.firestore()
            .collection("users")
            .document(authResult.user.uid)
            .setData([
                "name": authResult.user.displayName ?? "GitHub User",
                "email": authResult.user.email ?? ""
            ], merge: true)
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
