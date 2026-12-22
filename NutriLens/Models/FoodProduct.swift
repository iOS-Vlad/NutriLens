//
//  FoodProduct.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import Foundation

enum NutriScore: String, Codable, CaseIterable {
    case a = "A"
    case b = "B"
    case c = "C"
    case d = "D"
    case e = "E"
}

enum PortionUnit: String, CaseIterable {
    case grams
    case pieces
    case package
    
    var title: String {
        switch self {
        case .grams: return "Граммы"
        case .pieces: return "Штуки"
        case .package: return "Упаковка"
        }
    }
}

struct FoodProduct: Identifiable, Codable, Hashable {
    let id: String
    let barcode: String?
    let name: String
    let brand: String?
    let imageURL: String?
    let source: MealSource
    
    let per100g: Nutrients
    let nutriScore: NutriScore?
    let novaGroup: Int?
    let allergens: [String]
    
    let pieceWeightGrams: Int?
    let packageWeightGrams: Int?
    
    func nutrients(forGrams grams: Int) -> Nutrients {
        let factor = Double(grams) / 100.0
        return Nutrients(
            kcal: Int((Double(per100g.kcal) * factor).rounded()),
            protein: ((per100g.protein * factor) * 10).rounded() / 10.0,
            fat: ((per100g.fat * factor) * 10).rounded() / 10.0,
            carbs: ((per100g.carbs * factor) * 10).rounded() / 10.0
        )
    }
}

