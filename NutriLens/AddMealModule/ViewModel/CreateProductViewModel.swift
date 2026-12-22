//
//  CreateProductViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import SwiftUI
import Combine

@MainActor
final class CreateProductViewModel: ObservableObject {
    
    private let firebaseManager: FirebaseManagerProtocol
    
    @Published var barcodeText: String
    @Published var nameText: String = ""
    @Published var brandText: String = ""
    
    @Published var caloriesText: String = ""
    @Published var proteinText: String = ""
    @Published var fatText: String = ""
    @Published var carbsText: String = ""
    
    @Published var isSaving: Bool = false
    @Published var createdProduct: FoodProduct?
    @Published var errorMessage: String?
    
    init(initialBarcode: String = "", firebaseManager: FirebaseManagerProtocol? = nil) {
        self.barcodeText = initialBarcode
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
    }
    
    var parsedCalories: Int? {
        Int(caloriesText.trimmingCharacters(in: .whitespaces))
    }
    
    var parsedProtein: Double? {
        parseDouble(proteinText)
    }
    
    var parsedFat: Double? {
        parseDouble(fatText)
    }
    
    var parsedCarbs: Double? {
        parseDouble(carbsText)
    }
    
    var isCaloriesOutOfRange: Bool {
        guard let kcal = parsedCalories else { return false }
        return kcal < 0 || kcal > 900
    }
    
    var isFormValid: Bool {
        let hasName = !nameText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        guard hasName,
              let kcal = parsedCalories, kcal >= 0, kcal <= 900,
              let protein = parsedProtein, protein >= 0,
              let fat = parsedFat, fat >= 0,
              let carbs = parsedCarbs, carbs >= 0 else {
            return false
        }
        return true
    }
    
    private func parseDouble(_ text: String) -> Double? {
        let normalized = text
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }
    
    func saveProduct() async {
        guard isFormValid,
              let kcal = parsedCalories,
              let protein = parsedProtein,
              let fat = parsedFat,
              let carbs = parsedCarbs else {
            return
        }
        
        isSaving = true
        errorMessage = nil
        
        let trimmedBarcode = barcodeText.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedBrand = brandText.trimmingCharacters(in: .whitespacesAndNewlines)
        let productId = trimmedBarcode.isEmpty ? UUID().uuidString : trimmedBarcode
        
        let product = FoodProduct(
            id: productId,
            barcode: trimmedBarcode.isEmpty ? nil : trimmedBarcode,
            name: nameText.trimmingCharacters(in: .whitespacesAndNewlines),
            brand: trimmedBrand.isEmpty ? nil : trimmedBrand,
            imageURL: nil,
            source: .custom,
            per100g: Nutrients(kcal: kcal, protein: protein, fat: fat, carbs: carbs),
            nutriScore: nil,
            novaGroup: nil,
            allergens: [],
            pieceWeightGrams: nil,
            packageWeightGrams: nil
        )
        
        do {
            try await firebaseManager.saveCustomProduct(product)
            createdProduct = product
        } catch {
            errorMessage = error.localizedDescription
        }
        isSaving = false
    }
}

