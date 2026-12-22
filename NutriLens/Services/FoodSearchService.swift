//
//  FoodSearchService.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import Foundation
import FirebaseFirestore

protocol FoodSearchServiceProtocol {
    func searchProducts(query: String, page: Int) async throws -> [FoodProduct]
    func fetchProductByBarcode(_ barcode: String) async throws -> FoodProduct?
}

final class FoodSearchService: FoodSearchServiceProtocol {
    
    static let shared = FoodSearchService()
    
    private let apiClient: APIClient
    private let usdaApiKey: String
    
    init(apiClient: APIClient = URLSessionAPIClient(), usdaApiKey: String = "DEMO_KEY") {
        self.apiClient = apiClient
        self.usdaApiKey = usdaApiKey
    }
    
    func searchProducts(query: String, page: Int) async throws -> [FoodProduct] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        
        async let offTask = apiClient.request(
            FoodSearchEndpoint.searchOpenFoodFacts(query: trimmed, page: page),
            as: OFFSearchResponse.self
        )
        async let usdaTask = apiClient.request(
            FoodSearchEndpoint.searchUSDA(query: trimmed, page: page, apiKey: usdaApiKey),
            as: USDASearchResponse.self
        )
        
        let offProducts = (try? await offTask.products?.compactMap { $0.toFoodProduct() }) ?? []
        let usdaProducts = (try? await usdaTask.foods?.map { $0.toFoodProduct() }) ?? []
        
        return offProducts + usdaProducts
    }
    
    func fetchProductByBarcode(_ barcode: String) async throws -> FoodProduct? {
        let digitsOnly = barcode.filter(\.isNumber)
        guard !digitsOnly.isEmpty else { throw NetworkError.invalidURL }
        
        if let customProduct = try? await fetchCustomProductByBarcode(digitsOnly) {
            return customProduct
        }
        
        do {
            let response = try await apiClient.request(
                FoodSearchEndpoint.barcodeOpenFoodFacts(barcode: digitsOnly),
                as: OFFBarcodeResponse.self
            )
            guard response.status == 1, let dto = response.product else {
                return nil
            }
            return dto.toFoodProduct()
        } catch NetworkError.http(status: 404) {
            return nil
        }
    }
    
    private func fetchCustomProductByBarcode(_ barcode: String) async throws -> FoodProduct? {
        let snapshot = try await Firestore.firestore()
            .collection("customProducts")
            .whereField("barcode", isEqualTo: barcode)
            .limit(to: 1)
            .getDocuments()
        
        guard let doc = snapshot.documents.first else { return nil }
        let data = doc.data()
        let per100 = data["per100g"] as? [String: Any] ?? [:]
        
        return FoodProduct(
            id: doc.documentID,
            barcode: barcode,
            name: data["name"] as? String ?? "Продукт",
            brand: data["brand"] as? String,
            imageURL: nil,
            source: .custom,
            per100g: Nutrients(
                kcal: per100["kcal"] as? Int ?? 0,
                protein: per100["protein"] as? Double ?? 0,
                fat: per100["fat"] as? Double ?? 0,
                carbs: per100["carbs"] as? Double ?? 0
            ),
            nutriScore: nil,
            novaGroup: nil,
            allergens: [],
            pieceWeightGrams: nil,
            packageWeightGrams: nil
        )
    }
}

