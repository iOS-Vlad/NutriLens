//
//  ParametersAndGoalViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.12.2026.
//

import SwiftUI
import Combine

enum EditableParameterType: String, Identifiable {
    case gender
    case age
    case height
    case currentWeight
    case activity
    case goal
    case targetWeight
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .gender: return "Пол"
        case .age: return "Возраст"
        case .height: return "Рост"
        case .currentWeight: return "Текущий вес"
        case .activity: return "Активность"
        case .goal: return "Цель"
        case .targetWeight: return "Желаемый вес"
        }
    }
}

@MainActor
final class ParametersAndGoalViewModel: ObservableObject {
    
    private let firebaseManager: FirebaseManagerProtocol
    
    @Published var gender: Gender = .male
    @Published var age: Int = 24
    @Published var heightCm: Int = 178
    @Published var currentWeightKg: Double = 73.4
    @Published var activityLevel: ActivityLevel = .light
    @Published var goal: FitnessGoal = .lose
    @Published var targetWeightKg: Double = 68.0
    
    @Published private(set) var calculatedProfile: UserProfile?
    @Published var errorMessage: String?
    
    init(initialProfile: UserProfile?, firebaseManager: FirebaseManagerProtocol? = nil) {
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
        if let profile = initialProfile {
            self.gender = profile.gender
            self.age = profile.age
            self.heightCm = profile.heightCm
            self.currentWeightKg = profile.currentWeightKg
            self.activityLevel = profile.activityLevel
            self.goal = profile.goal
            self.targetWeightKg = profile.targetWeightKg
            self.calculatedProfile = profile
        } else {
            recalculateLocally()
        }
    }
    
    // MARK: - Пересчёт и сохранение в Firestore
    
    func recalculateAndSave(weightChanged: Bool = false) async {
        recalculateLocally()
        guard let updated = calculatedProfile else { return }
        
        do {
            try await firebaseManager.saveUserProfile(updated)
            if weightChanged {
                let formatter = DateFormatter()
                formatter.locale = Locale(identifier: "en_US_POSIX")
                formatter.dateFormat = "yyyy-MM-dd"
                try await firebaseManager.saveWeightLog(
                    dateKey: formatter.string(from: Date()),
                    weightKg: currentWeightKg
                )
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func recalculateLocally() {
        calculatedProfile = UserProfile.calculate(
            gender: gender,
            age: age,
            heightCm: heightCm,
            currentWeightKg: currentWeightKg,
            activityLevel: activityLevel,
            goal: goal,
            targetWeightKg: targetWeightKg
        )
    }
    
    // MARK: - Форматирование значений для строк
    
    var genderTitle: String {
        gender.title
    }
    
    var ageTitle: String {
        let mod10 = age % 10
        let mod100 = age % 100
        let suffix: String
        if mod10 == 1 && mod100 != 11 { suffix = "год" }
        else if (2...4).contains(mod10) && !(12...14).contains(mod100) { suffix = "года" }
        else { suffix = "лет" }
        return "\(age) \(suffix)"
    }
    
    var heightTitle: String {
        "\(heightCm) см"
    }
    
    var currentWeightTitle: String {
        "\(formatWeight(currentWeightKg)) кг"
    }
    
    var activityTitle: String {
        "\(activityLevel.title) \(activityLevel.multiplierText)"
    }
    
    var goalTitle: String {
        goal.title
    }
    
    var targetWeightTitle: String {
        "\(formatWeight(targetWeightKg)) кг"
    }
    
    // MARK: - Данные для зелёной карточки «ВАША НОРМА»
    
    var dailyCaloriesText: String {
        formatNumber(calculatedProfile?.dailyCalories ?? 2000)
    }
    
    var proteinGrams: Int { calculatedProfile?.proteinGrams ?? 150 }
    var fatGrams: Int { calculatedProfile?.fatGrams ?? 65 }
    var carbsGrams: Int { calculatedProfile?.carbsGrams ?? 200 }
    
    var waterLitersText: String {
        formatWeight(calculatedProfile?.waterLiters ?? 2.3)
    }
    
    var formulaExplanationText: String {
        let s = gender == .male ? 5.0 : -161.0
        let bmr = Int((10.0 * currentWeightKg + 6.25 * Double(heightCm) - 5.0 * Double(age) + s).rounded())
        let actFactor = String(format: "%g", activityLevel.multiplier).replacingOccurrences(of: ".", with: ",")
        
        let goalPart: String
        switch goal {
        case .lose: goalPart = " × 0,85 (похудение)"
        case .maintain: goalPart = " (поддержание)"
        case .gain: goalPart = " × 1,10 (набор)"
        }
        
        return "BMR \(formatNumber(bmr)) × \(actFactor) (активность)\(goalPart) — по формуле Миффлина — Сан-Жеора"
    }
    
    func formatWeight(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
    }
    
    private func formatNumber(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}


