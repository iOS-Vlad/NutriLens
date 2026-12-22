//
//  UserProfileModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 24.11.2026.
//

import Foundation

enum Gender: String, Codable, CaseIterable {
    case male
    case female
    
    var title: String {
        switch self {
        case .male: return L10n.UserProfile.Gender.male
        case .female: return L10n.UserProfile.Gender.female
        }
    }
    
    var iconName: AppSymbol {
        switch self {
        case .male: return .figureStand
        case .female: return .figureStandDress
        }
    }
}

enum ActivityLevel: String, Codable, CaseIterable {
    case sedentary
    case light
    case moderate
    case high
    
    var title: String {
        switch self {
        case .sedentary: return L10n.UserProfile.sedentary
        case .light: return L10n.UserProfile.light
        case .moderate: return L10n.UserProfile.moderate
        case .high: return L10n.UserProfile.high
        }
    }
    
    var subtitle: String {
        switch self {
        case .sedentary: return L10n.UserProfile.Little.movement
        case .light: return L10n.UserProfile.walking
        case .moderate: return L10n.UserProfile.workouts
        case .high: return L10n.UserProfile.exercise
        }
    }
    
    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .light: return 1.375
        case .moderate: return 1.55
        case .high: return 1.725
        }
    }
    
    var multiplierText: String {
        "×\(multiplier.formatted(.number.precision(.fractionLength(1...3))))"
    }
    
    var iconName: AppSymbol {
        switch self {
        case .sedentary: return .carFill
        case .light: return .figureWalk
        case .moderate: return .bicycle
        case .high: return .boltFill
        }
    }
}

enum FitnessGoal: String, Codable, CaseIterable {
    case lose
    case maintain
    case gain
    
    var title: String {
        switch self {
        case .lose: return L10n.UserProfile.lose
        case .maintain: return L10n.UserProfile.maintain
        case .gain: return L10n.UserProfile.gain
        }
    }
    
    var iconName: AppSymbol {
        switch self {
        case .lose: return .chartLineDowntrendXyaxis
        case .maintain: return .equal
        case .gain: return .chartLineUptrendXyaxis
        }
    }
    
    var calorieMultiplier: Double {
        switch self {
        case .lose: return 0.85
        case .maintain: return 1.0
        case .gain: return 1.10
        }
    }
}

struct UserProfile: Codable, Identifiable {
    var id: String { UUID().uuidString }
    let gender: Gender
    let age: Int
    let heightCm: Int
    let currentWeightKg: Double
    let activityLevel: ActivityLevel
    let goal: FitnessGoal
    let targetWeightKg: Double
    
    let dailyCalories: Int
    let proteinGrams: Int
    let fatGrams: Int
    let carbsGrams: Int
    let waterLiters: Double
    
    var waterGlasses: Int {
        Int((waterLiters * 1000 / 250).rounded())
    }
    
    static func calculate(
        gender: Gender,
        age: Int,
        heightCm: Int,
        currentWeightKg: Double,
        activityLevel: ActivityLevel,
        goal: FitnessGoal,
        targetWeightKg: Double
    ) -> UserProfile {
        let baseBMR = (10.0 * currentWeightKg) + (6.25 * Double(heightCm)) - (5.0 * Double(age))
        let bmr = gender == .male ? (baseBMR + 5.0) : (baseBMR - 161.0)
        
        let tdee = bmr * activityLevel.multiplier
        let targetCalories = max(1200, Int((tdee * goal.calorieMultiplier).rounded()))
        
        let protein = Int((Double(targetCalories) * 0.30 / 4.0).rounded())
        let fat = Int((Double(targetCalories) * 0.30 / 9.0).rounded())
        let carbs = Int((Double(targetCalories) * 0.40 / 4.0).rounded())
        
        let rawWater = currentWeightKg * 0.032
        let water = (rawWater * 10).rounded() / 10.0
        
        return UserProfile(
            gender: gender,
            age: age,
            heightCm: heightCm,
            currentWeightKg: currentWeightKg,
            activityLevel: activityLevel,
            goal: goal,
            targetWeightKg: goal == .maintain ? currentWeightKg : targetWeightKg,
            dailyCalories: targetCalories,
            proteinGrams: protein,
            fatGrams: fat,
            carbsGrams: carbs,
            waterLiters: water
        )
    }
}
