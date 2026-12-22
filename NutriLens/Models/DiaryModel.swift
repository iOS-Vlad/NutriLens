//
//  DiaryModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 16.12.2026.
//

import Foundation
import FirebaseFirestore

struct Nutrients: Codable, Hashable {
    let kcal: Int
    let protein: Double
    let fat: Double
    let carbs: Double
    
    static let zero = Nutrients(kcal: 0, protein: 0, fat: 0, carbs: 0)
}

enum MealType: String, Codable, CaseIterable {
    case breakfast
    case lunch
    case dinner
    case snack
    
    var title: String {
        switch self {
        case .breakfast: return L10n.Diary.breakfast
        case .lunch: return L10n.Diary.lunch
        case .dinner: return L10n.Diary.dinner
        case .snack: return L10n.Diary.snack
        }
    }
}

enum MealSource: String, Codable, Hashable {
    case off
    case usda
    case custom
    case photo
}

struct DiaryDay: Codable {
    let date: String
    let waterMl: Int?
    let totals: Nutrients?
}

struct MealEntry: Identifiable, Codable {
    @DocumentID var id: String?
    let mealType: MealType
    let source: MealSource
    let productId: String?
    let name: String
    let brand: String?
    let imageURL: String?
    let grams: Int
    let nutrients: Nutrients
    let createdAt: Date
}
