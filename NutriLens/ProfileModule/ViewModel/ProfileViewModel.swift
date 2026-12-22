//
//  ProfileViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.12.2026.
//

import SwiftUI
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {
    
    private let firebaseManager: FirebaseManagerProtocol
    
    init(firebaseManager: FirebaseManagerProtocol? = nil) {
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
    }
    
    @Published private(set) var isGuest: Bool = true
    @Published private(set) var userName: String = "Гость"
    @Published private(set) var userSubtitle: String = "Данные только на этом телефоне"
    
    @Published private(set) var userProfile: UserProfile?
    @Published private(set) var allergens: [String] = []
    @Published private(set) var favoritesCount: Int = 0
    @Published private(set) var customProductsCount: Int = 0
    @Published private(set) var remainingCaloriesToday: Int = 2000
    @Published private(set) var diaryDaysCount: Int = 0
    
    @Published var errorMessage: String?
    @Published private(set) var linkedProviders: [String] = []
    @Published var avatarImage: UIImage?
    
    var avatarInitial: String {
        let trimmed = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        return String(trimmed.prefix(1)).uppercased()
    }
    
    var hasGoogleLinked: Bool {
        linkedProviders.contains("google.com")
    }
    
    var hasGitHubLinked: Bool {
        linkedProviders.contains("github.com")
    }
        
    func loadProfileData() async {
        self.isGuest = firebaseManager.isAnonymousUser
        self.linkedProviders = firebaseManager.linkedProviderIDs
        loadSavedAvatar()
        
        if isGuest {
            self.userName = "Гость"
            self.userSubtitle = "Данные только на этом телефоне"
        } else {
            let name = firebaseManager.currentUserDisplayName
            self.userName = (name?.isEmpty == false ? name! : "Пользователь")
            self.userSubtitle = firebaseManager.currentUserEmail ?? ""
        }
        
        let todayKey = Self.todayDateKey()
        
        do {
            async let profileTask = firebaseManager.fetchUserProfile()
            async let allergensTask = firebaseManager.fetchUserAllergens()
            async let favCountTask = firebaseManager.fetchFavoritesCount()
            async let customCountTask = firebaseManager.fetchCustomProductsCount()
            async let todayDiaryTask = firebaseManager.fetchDiaryDay(dateKey: todayKey)
            async let daysCountTask = firebaseManager.fetchDiaryDaysCount()
            
            let (profile, fetchedAllergens, favCount, customCount, diaryDay, daysCount) = try await (
                profileTask,
                allergensTask,
                favCountTask,
                customCountTask,
                todayDiaryTask,
                daysCountTask
            )
            
            self.userProfile = profile
            self.allergens = fetchedAllergens
            self.favoritesCount = favCount
            self.customProductsCount = customCount
            self.diaryDaysCount = daysCount
            
            let norm = profile?.dailyCalories ?? 2000
            let consumed = diaryDay?.totals?.kcal ?? 0
            self.remainingCaloriesToday = max(0, norm - consumed)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func signOut() {
        do {
            try firebaseManager.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    var parametersSubtitle: String {
        guard let profile = userProfile else {
            return "Настройте норму калорий и цель"
        }
        let kcalStr = formatNumber(profile.dailyCalories)
        let weightStr = formatWeight(profile.targetWeightKg)
        switch profile.goal {
        case .lose: return "\(kcalStr) ккал · похудеть до \(weightStr) кг"
        case .maintain: return "\(kcalStr) ккал · поддержание \(weightStr) кг"
        case .gain: return "\(kcalStr) ккал · набрать до \(weightStr) кг"
        }
    }
    
    var allergensSubtitle: String {
        guard !allergens.isEmpty else { return "Не выбраны" }
        return allergens.joined(separator: ", ")
    }
    
    var favoritesSubtitle: String {
        "\(favoritesCount) \(pluralize(favoritesCount, one: "продукт", few: "продукта", many: "продуктов"))"
    }
    
    var customProductsSubtitle: String {
        "\(customProductsCount) добавлено вами"
    }
    
    var recipesSubtitle: String {
        "Осталось \(formatNumber(remainingCaloriesToday)) ккал на сегодня"
    }
    
    func saveAvatar(_ image: UIImage) {
        self.avatarImage = image
        guard let data = image.jpegData(compressionQuality: 0.8),
              let url = avatarFileURL() else { return }
        try? data.write(to: url)
    }
    
    private func loadSavedAvatar() {
        guard let url = avatarFileURL(),
              let data = try? Data(contentsOf: url),
              let image = UIImage(data: data) else {
            self.avatarImage = nil
            return
        }
        self.avatarImage = image
    }
    
    private func avatarFileURL() -> URL? {
        let emailKey = userSubtitle.isEmpty ? "guest" : userSubtitle
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent("avatar_\(emailKey.hashValue).jpg")
    }
    
    // MARK: - Helpers
    private func formatNumber(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
    
    private func formatWeight(_ value: Double) -> String {
        String(format: "%.0f", value)
    }
    
    private func pluralize(_ count: Int, one: String, few: String, many: String) -> String {
        let mod10 = count % 10
        let mod100 = count % 100
        if mod10 == 1 && mod100 != 11 { return one }
        if (2...4).contains(mod10) && !(12...14).contains(mod100) { return few }
        return many
    }
    
    private static func todayDateKey() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}

