//
//  ProductDetailViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import SwiftUI
import Combine

@MainActor
final class ProductDetailViewModel: ObservableObject {
    
    let product: FoodProduct
    private let firebaseManager: FirebaseManagerProtocol
    
    @Published var selectedUnit: PortionUnit = .grams
    @Published var amountValue: Int = 100
    @Published var selectedMealType: MealType
    
    @Published private(set) var isFavorite: Bool = false
    @Published private(set) var matchedAllergens: [String] = []
    
    @Published var isSaving: Bool = false
    @Published var isSavedSuccessfully: Bool = false
    @Published var errorMessage: String?
    
    init(
        product: FoodProduct,
        initialMealType: MealType = .breakfast,
        firebaseManager: FirebaseManagerProtocol? = nil
    ) {
        self.product = product
        self.selectedMealType = initialMealType
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
        
        if let pkg = product.packageWeightGrams, pkg > 0 {
            self.amountValue = pkg
        } else {
            self.amountValue = 100
        }
    }
    
    var totalGrams: Int {
        switch selectedUnit {
        case .grams:
            return max(1, amountValue)
        case .pieces:
            let unitWeight = product.pieceWeightGrams ?? 50
            return max(1, amountValue * unitWeight)
        case .package:
            let pkgWeight = product.packageWeightGrams ?? 100
            return max(1, amountValue * pkgWeight)
        }
    }
    
    var currentNutrients: Nutrients {
        product.nutrients(forGrams: totalGrams)
    }
    
    var unitShortTitle: String {
        switch selectedUnit {
        case .grams: return "г"
        case .pieces: return "шт."
        case .package: return "уп."
        }
    }
    
    var stepSize: Int {
        selectedUnit == .grams ? 10 : 1
    }
    
    func selectUnit(_ unit: PortionUnit) {
        selectedUnit = unit
        switch unit {
        case .grams:
            amountValue = product.packageWeightGrams ?? 100
        case .pieces, .package:
            amountValue = 1
        }
    }
    
    func incrementAmount() {
        amountValue += stepSize
    }
    
    func decrementAmount() {
        let next = amountValue - stepSize
        amountValue = max(selectedUnit == .grams ? 5 : 1, next)
    }
    
    func loadMetadata() async {
        do {
            async let favTask = firebaseManager.isFavoriteProduct(productId: product.id)
            async let allergensTask = firebaseManager.fetchUserAllergens()
            
            let (fav, userAllergens) = try await (favTask, allergensTask)
            self.isFavorite = fav
            
            let userSet = Set(userAllergens.map { $0.lowercased() })
            let matched = product.allergens.filter { userSet.contains($0.lowercased()) }
            self.matchedAllergens = matched.map { Self.localizeAllergen($0) }
        } catch {
        }
    }
    
    func toggleFavorite() async {
        do {
            isFavorite = try await firebaseManager.toggleFavoriteProduct(product)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func addToDiary() async {
        isSaving = true
        errorMessage = nil
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        let todayKey = formatter.string(from: Date())
        
        let entry = MealEntry(
            mealType: selectedMealType,
            source: product.source,
            productId: product.id,
            name: product.name,
            brand: product.brand,
            imageURL: product.imageURL,
            grams: totalGrams,
            nutrients: currentNutrients,
            createdAt: Date()
        )
        
        do {
            try await firebaseManager.addMealEntry(entry, dateKey: todayKey)
            isSavedSuccessfully = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isSaving = false
    }
    
    private static func localizeAllergen(_ code: String) -> String {
        switch code.lowercased() {
        case "milk": return "молоко"
        case "gluten": return "глютен"
        case "nuts": return "орехи"
        case "eggs": return "яйца"
        case "soy": return "сою"
        case "fish": return "рыбу"
        default: return code
        }
    }
}

