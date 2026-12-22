//
//  ProgressModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.12.2026.
//

import Foundation

enum ProgressPeriod: Int, CaseIterable {
    case week = 7
    case month = 30
    case quarter = 90
    
    var title: String {
        switch self {
        case .week: return "7 дней"
        case .month: return "30 дней"
        case .quarter: return "90 дней"
        }
    }
}

struct WeightLogEntry: Identifiable, Codable, Hashable {
    var id: String { date }
    let date: String
    let weightKg: Double
}

struct DailyCaloriePoint: Identifiable {
    let id = UUID()
    let date: Date
    let shortLabel: String
    let kcal: Int
}

struct AchievementItem: Identifiable {
    let id: String
    let title: String
    let icon: String
    let colorHex: String
    let isUnlocked: Bool
}

