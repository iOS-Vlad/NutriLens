//
//  FoodSearchViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import SwiftUI
import Combine

@MainActor
final class FoodSearchViewModel: ObservableObject {
    
    private let searchService: FoodSearchServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    private let historyKey = "nutrilens_search_history"
    
    @Published var searchQuery: String = ""
    @Published private(set) var results: [FoodProduct] = []
    @Published private(set) var searchHistory: [String] = []
    
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isLoadingMore: Bool = false
    @Published var errorMessage: String?
    
    private var currentPage: Int = 1
    private var canLoadMore: Bool = true
    
    let frequentProducts: [FoodProduct] = [
        FoodProduct(
            id: "freq_oatmeal", barcode: nil, name: "Овсяная каша на воде", brand: nil, imageURL: nil,
            source: .usda, per100g: Nutrients(kcal: 88, protein: 3.0, fat: 1.7, carbs: 15.0),
            nutriScore: .a, novaGroup: 1, allergens: ["gluten"], pieceWeightGrams: nil, packageWeightGrams: 250
        ),
        FoodProduct(
            id: "freq_egg", barcode: nil, name: "Яйцо куриное", brand: nil, imageURL: nil,
            source: .usda, per100g: Nutrients(kcal: 155, protein: 12.6, fat: 10.6, carbs: 1.1),
            nutriScore: .a, novaGroup: 1, allergens: ["eggs"], pieceWeightGrams: 55, packageWeightGrams: nil
        ),
        FoodProduct(
            id: "freq_chicken", barcode: nil, name: "Куриная грудка", brand: nil, imageURL: nil,
            source: .usda, per100g: Nutrients(kcal: 165, protein: 31.0, fat: 3.6, carbs: 0.0),
            nutriScore: .a, novaGroup: 1, allergens: [], pieceWeightGrams: nil, packageWeightGrams: 200
        ),
        FoodProduct(
            id: "freq_banana", barcode: nil, name: "Банан", brand: nil, imageURL: nil,
            source: .usda, per100g: Nutrients(kcal: 89, protein: 1.1, fat: 0.3, carbs: 22.8),
            nutriScore: .a, novaGroup: 1, allergens: [], pieceWeightGrams: 120, packageWeightGrams: nil
        )
    ]
    
    init(searchService: FoodSearchServiceProtocol? = nil) {
        self.searchService = searchService ?? FoodSearchService.shared
        self.searchHistory = UserDefaults.standard.stringArray(forKey: historyKey) ?? []
        setupDebounce()
    }
    
    private func setupDebounce() {
        $searchQuery
            .debounce(for: .milliseconds(700), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                guard let self else { return }
                Task { await self.performInitialSearch(query: query) }
            }
            .store(in: &cancellables)
    }
    
    func performInitialSearch(query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            results = []
            canLoadMore = true
            currentPage = 1
            return
        }
        
        isLoading = true
        errorMessage = nil
        currentPage = 1
        canLoadMore = true
        
        do {
            let items = try await searchService.searchProducts(query: trimmed, page: 1)
            results = items
            canLoadMore = !items.isEmpty
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func loadNextPageIfNeeded(currentItem: FoodProduct) async {
        guard !isLoading, !isLoadingMore, canLoadMore else { return }
        guard results.last?.id == currentItem.id else { return }
        
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        isLoadingMore = true
        let nextPage = currentPage + 1
        
        do {
            let moreItems = try await searchService.searchProducts(query: trimmed, page: nextPage)
            if moreItems.isEmpty {
                canLoadMore = false
            } else {
                currentPage = nextPage
                let existingIds = Set(results.map { $0.id })
                let uniqueNew = moreItems.filter { !existingIds.contains($0.id) }
                results.append(contentsOf: uniqueNew)
            }
        } catch {
        }
        isLoadingMore = false
    }
    
    func selectHistoryQuery(_ query: String) {
        searchQuery = query
    }
    
    func clearHistory() {
        searchHistory = []
        UserDefaults.standard.removeObject(forKey: historyKey)
    }
    
    func commitSearchToHistory() {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return }
        
        var updated = searchHistory.filter { $0.caseInsensitiveCompare(trimmed) != .orderedSame }
        updated.insert(trimmed, at: 0)
        if updated.count > 10 {
            updated = Array(updated.prefix(10))
        }
        searchHistory = updated
        UserDefaults.standard.set(updated, forKey: historyKey)
    }
}

