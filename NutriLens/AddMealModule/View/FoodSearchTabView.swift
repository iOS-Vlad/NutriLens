//
//  FoodSearchTabView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import SwiftUI

struct FoodSearchTabView: View {
    
    @StateObject private var viewModel = FoodSearchViewModel()
    let onSelectProduct: (FoodProduct) -> Void
    let onCreateCustomTap: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            searchBarSection
            
            if viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                idleContentSection
            } else {
                resultsListSection
            }
        }
        .padding(.horizontal, 16)
    }
    
    private var searchBarSection: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(.textTertiary)
            TextField("Продукт или блюдо", text: $viewModel.searchQuery)
                .font(.appMedium(of: 15))
                .foregroundStyle(.textPrimary)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .onSubmit {
                    viewModel.commitSearchToHistory()
                }
            
            if !viewModel.searchQuery.isEmpty {
                Button {
                    viewModel.searchQuery = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(.textTertiary)
                }
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 46)
        .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 14))
    }
    
    private var idleContentSection: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("ЧАСТО ДОБАВЛЯЕМЫЕ")
                        .font(.appBold(of: 11))
                        .foregroundStyle(.textTertiary)
                        .tracking(0.6)
                    
                    ForEach(viewModel.frequentProducts) { product in
                        productRow(product)
                    }
                }
                
                if !viewModel.searchHistory.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("ИСТОРИЯ ПОИСКА")
                                .font(.appBold(of: 11))
                                .foregroundStyle(.textTertiary)
                                .tracking(0.6)
                            Spacer()
                            Button("Очистить") {
                                viewModel.clearHistory()
                            }
                            .font(.appSemiBold(of: 12))
                            .foregroundStyle(Color(.brandPrimary))
                        }
                        
                        ForEach(viewModel.searchHistory, id: \.self) { query in
                            Button {
                                viewModel.selectHistoryQuery(query)
                            } label: {
                                HStack(spacing: 10) {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .font(.system(size: 14))
                                        .foregroundStyle(.textTertiary)
                                    Text(query)
                                        .font(.appMedium(of: 14))
                                        .foregroundStyle(.textPrimary)
                                    Spacer()
                                }
                                .padding(.vertical, 6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
    }
    
    private var resultsListSection: some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 10) {
                if viewModel.isLoading {
                    ProgressView()
                        .padding(.top, 32)
                } else {
                    ForEach(viewModel.results) { product in
                        productRow(product)
                            .onAppear {
                                Task { await viewModel.loadNextPageIfNeeded(currentItem: product) }
                            }
                    }
                    
                    if viewModel.isLoadingMore {
                        ProgressView()
                            .padding(.vertical, 12)
                    }
                    createCustomProductCard
                        .padding(.top, 8)
                }
            }
            .padding(.top, 4)
            .padding(.bottom, 24)
        }
    }
    
    private func productRow(_ product: FoodProduct) -> some View {
        Button {
            if !viewModel.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                viewModel.commitSearchToHistory()
            }
            onSelectProduct(product)
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(product.name)
                        .font(.appBold(of: 15))
                        .foregroundStyle(.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: 6) {
                        if let brand = product.brand, !brand.isEmpty {
                            Text(brand)
                                .font(.appMedium(of: 12))
                                .foregroundStyle(.textSecondary)
                                .lineLimit(1)
                        }
                        Text(product.source.rawValue.uppercased())
                            .font(.appBold(of: 10))
                            .foregroundStyle(product.source == .off ? .orange : .blue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                (product.source == .off ? Color.orange : Color.blue).opacity(0.12),
                                in: Capsule()
                            )
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(product.per100g.kcal) ккал")
                        .font(.appBold(of: 14))
                        .foregroundStyle(.textPrimary)
                        .monospacedDigit()
                    Text("на 100 г")
                        .font(.appMedium(of: 11))
                        .foregroundStyle(.textTertiary)
                }
            }
            .padding(14)
            .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
    
    private var createCustomProductCard: some View {
        Button(action: onCreateCustomTap) {
            HStack(spacing: 12) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Color(.brandPrimary))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Не нашли нужный продукт?")
                        .font(.appBold(of: 14))
                        .foregroundStyle(.textPrimary)
                    Text("Добавить свой продукт вручную")
                        .font(.appMedium(of: 12))
                        .foregroundStyle(.textSecondary)
                }
                Spacer()
            }
            .padding(14)
            .background(Color(.brandPrimary).opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

