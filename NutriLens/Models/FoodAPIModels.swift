//
//  FoodAPIModels.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import Foundation

struct OFFSearchResponse: Decodable {
    let products: [OFFProductDTO]?
}

struct OFFBarcodeResponse: Decodable {
    let status: Int?
    let product: OFFProductDTO?
}

struct OFFProductDTO: Decodable {
    let code: String?
    let productName: String?
    let productNameRu: String?
    let brands: String?
    let imageFrontSmallUrl: String?
    let imageFrontUrl: String?
    let nutriments: OFFNutrimentsDTO?
    let nutriscoreGrade: String?
    let novaGroup: Double?
    let allergensTags: [String]?
    
    enum CodingKeys: String, CodingKey {
        case code
        case productName = "product_name"
        case productNameRu = "product_name_ru"
        case brands
        case imageFrontSmallUrl = "image_front_small_url"
        case imageFrontUrl = "image_front_url"
        case nutriments
        case nutriscoreGrade = "nutriscore_grade"
        case novaGroup = "nova_group"
        case allergensTags = "allergens_tags"
    }
    
    func toFoodProduct() -> FoodProduct? {
        let resolvedName = (productNameRu?.isEmpty == false ? productNameRu : productName)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard let name = resolvedName, !name.isEmpty else { return nil }
        
        let kcal = Int((nutriments?.energyKcal100g ?? 0).rounded())
        let protein = ((nutriments?.proteins100g ?? 0) * 10).rounded() / 10.0
        let fat = ((nutriments?.fat100g ?? 0) * 10).rounded() / 10.0
        let carbs = ((nutriments?.carbohydrates100g ?? 0) * 10).rounded() / 10.0
        
        let parsedNutri = nutriscoreGrade.flatMap { NutriScore(rawValue: $0.uppercased()) }
        let cleanedAllergens = (allergensTags ?? []).map { tag in
            tag.replacingOccurrences(of: "en:", with: "")
               .replacingOccurrences(of: "ru:", with: "")
        }
        
        return FoodProduct(
            id: code ?? UUID().uuidString,
            barcode: code,
            name: name,
            brand: brands,
            imageURL: imageFrontUrl ?? imageFrontSmallUrl,
            source: .off,
            per100g: Nutrients(kcal: kcal, protein: protein, fat: fat, carbs: carbs),
            nutriScore: parsedNutri,
            novaGroup: novaGroup.map { Int($0.rounded()) },
            allergens: cleanedAllergens,
            pieceWeightGrams: nil,
            packageWeightGrams: nil
        )
    }
}

struct OFFNutrimentsDTO: Decodable {
    let energyKcal100g: Double?
    let proteins100g: Double?
    let fat100g: Double?
    let carbohydrates100g: Double?
    
    enum CodingKeys: String, CodingKey {
        case energyKcal100g = "energy-kcal_100g"
        case proteins100g = "proteins_100g"
        case fat100g = "fat_100g"
        case carbohydrates100g = "carbohydrates_100g"
    }
}

struct USDASearchResponse: Decodable {
    let foods: [USDAFoodDTO]?
}

struct USDAFoodDTO: Decodable {
    let fdcId: Int
    let description: String
    let brandOwner: String?
    let foodNutrients: [USDANutrientDTO]?
    
    func toFoodProduct() -> FoodProduct {
        var kcal = 0
        var protein = 0.0
        var fat = 0.0
        var carbs = 0.0
        
        for item in foodNutrients ?? [] {
            let val = item.value ?? 0
            switch item.nutrientId {
            case 1008: kcal = Int(val.rounded())
            case 1003: protein = (val * 10).rounded() / 10.0
            case 1004: fat = (val * 10).rounded() / 10.0
            case 1005: carbs = (val * 10).rounded() / 10.0
            default: break
            }
        }
        
        return FoodProduct(
            id: "usda_\(fdcId)",
            barcode: nil,
            name: description.capitalized,
            brand: brandOwner,
            imageURL: nil,
            source: .usda,
            per100g: Nutrients(kcal: kcal, protein: protein, fat: fat, carbs: carbs),
            nutriScore: nil,
            novaGroup: nil,
            allergens: [],
            pieceWeightGrams: nil,
            packageWeightGrams: nil
        )
    }
}

struct USDANutrientDTO: Decodable {
    let nutrientId: Int?
    let value: Double?
}

