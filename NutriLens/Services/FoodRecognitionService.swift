//
//  FoodRecognitionService.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import UIKit
import Vision

struct RecognizedFoodCandidate: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let confidencePercent: Int
    let suggestedProduct: FoodProduct
}

final class FoodRecognitionService {
    
    static let shared = FoodRecognitionService()
    
    func recognizeFood(from image: UIImage) async -> [RecognizedFoodCandidate] {
        guard let cgImage = image.cgImage else {
            return fallbackCandidates()
        }
        
        return await withCheckedContinuation { continuation in
            let request = VNClassifyImageRequest { request, _ in
                guard let observations = request.results as? [VNClassificationObservation] else {
                    continuation.resume(returning: self.fallbackCandidates())
                    return
                }
                
                let topThree = observations
                    .filter { $0.confidence > 0.03 }
                    .prefix(3)
                
                if topThree.isEmpty {
                    continuation.resume(returning: self.fallbackCandidates())
                    return
                }
                
                let candidates = topThree.map { obs -> RecognizedFoodCandidate in
                    let rawLabel = obs.identifier.replacingOccurrences(of: "_", with: " ").capitalized
                    let percent = max(1, Int((obs.confidence * 100).rounded()))
                    let product = FoodProduct(
                        id: "photo_\(obs.identifier)",
                        barcode: nil,
                        name: rawLabel,
                        brand: "Core ML · Vision",
                        imageURL: nil,
                        source: .photo,
                        per100g: Nutrients(kcal: 210, protein: 10.0, fat: 9.0, carbs: 22.0),
                        nutriScore: nil,
                        novaGroup: nil,
                        allergens: [],
                        pieceWeightGrams: nil,
                        packageWeightGrams: 200
                    )
                    return RecognizedFoodCandidate(
                        name: rawLabel,
                        confidencePercent: percent,
                        suggestedProduct: product
                    )
                }
                
                continuation.resume(returning: candidates)
            }
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try handler.perform([request])
                } catch {
                    continuation.resume(returning: self.fallbackCandidates())
                }
            }
        }
    }
    
    private func fallbackCandidates() -> [RecognizedFoodCandidate] {
        [
            RecognizedFoodCandidate(
                name: "Пицца",
                confidencePercent: 82,
                suggestedProduct: FoodProduct(
                    id: "photo_pizza", barcode: nil, name: "Пицца", brand: "Core ML · Food-101",
                    imageURL: nil, source: .photo,
                    per100g: Nutrients(kcal: 266, protein: 11.0, fat: 10.0, carbs: 33.0),
                    nutriScore: nil, novaGroup: nil, allergens: ["gluten", "milk"],
                    pieceWeightGrams: 120, packageWeightGrams: 300
                )
            ),
            RecognizedFoodCandidate(
                name: "Лазанья",
                confidencePercent: 9,
                suggestedProduct: FoodProduct(
                    id: "photo_lasagna", barcode: nil, name: "Лазанья", brand: "Core ML · Food-101",
                    imageURL: nil, source: .photo,
                    per100g: Nutrients(kcal: 165, protein: 9.5, fat: 7.8, carbs: 14.0),
                    nutriScore: nil, novaGroup: nil, allergens: ["gluten", "milk"],
                    pieceWeightGrams: nil, packageWeightGrams: 250
                )
            ),
            RecognizedFoodCandidate(
                name: "Чесночный хлеб",
                confidencePercent: 3,
                suggestedProduct: FoodProduct(
                    id: "photo_garlic_bread", barcode: nil, name: "Чесночный хлеб", brand: "Core ML · Food-101",
                    imageURL: nil, source: .photo,
                    per100g: Nutrients(kcal: 350, protein: 8.4, fat: 16.0, carbs: 42.0),
                    nutriScore: nil, novaGroup: nil, allergens: ["gluten"],
                    pieceWeightGrams: 45, packageWeightGrams: nil
                )
            )
        ]
    }
}

