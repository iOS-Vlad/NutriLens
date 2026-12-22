//
//  ProductDetailView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import SwiftUI

struct ProductDetailView: View {
    
    @StateObject private var viewModel: ProductDetailViewModel
    @Environment(\.dismiss) private var dismiss
    let onProductAdded: () -> Void
    
    init(
        product: FoodProduct,
        initialMealType: MealType = .breakfast,
        onProductAdded: @escaping () -> Void = {}
    ) {
        _viewModel = StateObject(
            wrappedValue: ProductDetailViewModel(
                product: product,
                initialMealType: initialMealType
            )
        )
        self.onProductAdded = onProductAdded
    }
    
    var body: some View {
        ZStack {
            Color.bgPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    topImageHeader
                    
                    VStack(alignment: .leading, spacing: 16) {
                        productTitleSection
                        scoresSection
                        allergenWarningBanner
                        nutritionTableCard
                        portionControlSection
                        mealTypeSection
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 100)
            }
        }
        .safeAreaInset(edge: .bottom) {
            bottomAddButton
        }
        .navigationBarBackButtonHidden(true)
        .task {
            await viewModel.loadMetadata()
        }
        .onChange(of: viewModel.isSavedSuccessfully) { saved in
            if saved {
                onProductAdded()
                dismiss()
            }
        }
        .alert("Ошибка", isPresented: $viewModel.errorMessage.isNotNil()) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
    
    private var topImageHeader: some View {
        ZStack(alignment: .top) {
            Color(.bgSurface)
                .frame(height: 220)
            
            if let urlString = viewModel.product.imageURL, let url = URL(string: urlString) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    Image(symbol: .forkKnife)
                        .font(.system(size: 44))
                        .foregroundStyle(.textTertiary)
                }
                .frame(height: 150)
                .padding(.top, 44)
            } else {
                Image(symbol: .forkKnife)
                    .font(.system(size: 48))
                    .foregroundStyle(.textTertiary)
                    .padding(.top, 80)
            }
            
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.textPrimary)
                        .frame(width: 38, height: 38)
                        .background(Color(.bgPrimary), in: Circle())
                }
                
                Spacer()
                
                Button {
                    Task { await viewModel.toggleFavorite() }
                } label: {
                    Image(systemName: viewModel.isFavorite ? "star.fill" : "star")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(viewModel.isFavorite ? .orange : .textSecondary)
                        .frame(width: 38, height: 38)
                        .background(Color(.bgPrimary), in: Circle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
        }
    }
    
    private var productTitleSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(viewModel.product.source.rawValue.uppercased())
                    .font(.appBold(of: 10))
                    .foregroundStyle(.orange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.orange.opacity(0.12), in: Capsule())
                
                if let barcode = viewModel.product.barcode {
                    Text(barcode)
                        .font(.appMedium(of: 12))
                        .foregroundStyle(.textTertiary)
                        .monospacedDigit()
                }
            }
            Text(viewModel.product.name)
                .font(.displayBold(of: 24))
                .foregroundStyle(.textPrimary)
            
            if let brand = viewModel.product.brand, !brand.isEmpty {
                Text(brand)
                    .font(.appMedium(of: 14))
                    .foregroundStyle(.textSecondary)
            }
        }
    }
    
    @ViewBuilder
    private var scoresSection: some View {
        if viewModel.product.nutriScore != nil || viewModel.product.novaGroup != nil {
            HStack(spacing: 16) {
                if let score = viewModel.product.nutriScore {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("NUTRI-SCORE")
                            .font(.appBold(of: 10))
                            .foregroundStyle(.textTertiary)
                        
                        HStack(spacing: 2) {
                            ForEach(NutriScore.allCases, id: \.self) { item in
                                let isCurrent = item == score
                                Text(item.rawValue)
                                    .font(.appBold(of: isCurrent ? 14 : 11))
                                    .foregroundStyle(.white)
                                    .frame(width: isCurrent ? 30 : 22, height: isCurrent ? 30 : 24)
                                    .background(nutriColor(item), in: RoundedRectangle(cornerRadius: 6))
                            }
                        }
                    }
                }
                
                if let nova = viewModel.product.novaGroup {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("NOVA")
                            .font(.appBold(of: 10))
                            .foregroundStyle(.textTertiary)
                        Text("\(nova)")
                            .font(.appBold(of: 14))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(novaColor(nova), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }
    
    private func nutriColor(_ score: NutriScore) -> Color {
        switch score {
        case .a: return Color(red: 0.02, green: 0.51, blue: 0.25)
        case .b: return Color(red: 0.52, green: 0.73, blue: 0.18)
        case .c: return Color(red: 0.99, green: 0.80, blue: 0.02)
        case .d: return Color(red: 0.93, green: 0.50, blue: 0.02)
        case .e: return Color(red: 0.90, green: 0.24, blue: 0.07)
        }
    }
    
    private func novaColor(_ group: Int) -> Color {
        switch group {
        case 1: return .green
        case 2: return .blue
        case 3: return .orange
        default: return .red
        }
    }
    
    @ViewBuilder
    private var allergenWarningBanner: some View {
        if !viewModel.matchedAllergens.isEmpty {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(.orange)
                    .padding(.top, 2)
                
                Text("Содержит \(viewModel.matchedAllergens.joined(separator: ", ")). Этот аллерген отмечен в вашем профиле.")
                    .font(.appSemiBold(of: 13))
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
        }
    }
    
    private var nutritionTableCard: some View {
        let per100 = viewModel.product.per100g
        let portion = viewModel.currentNutrients
        
        return VStack(spacing: 12) {
            HStack {
                Text("ПИЩЕВАЯ ЦЕННОСТЬ")
                    .font(.appBold(of: 10))
                    .foregroundStyle(.textTertiary)
                Spacer()
                Text("100 г")
                    .font(.appSemiBold(of: 12))
                    .foregroundStyle(.textTertiary)
                    .frame(width: 64, alignment: .trailing)
                Text("\(viewModel.totalGrams) г")
                    .font(.appBold(of: 12))
                    .foregroundStyle(Color(.brandPrimary))
                    .frame(width: 72, alignment: .trailing)
            }
            
            Divider()
            nutritionRow(title: "Калории", v100: "\(per100.kcal) ккал", vPortion: "\(portion.kcal) ккал", isBold: true)
            nutritionRow(title: "Белки", v100: "\(formatMacro(per100.protein)) г", vPortion: "\(formatMacro(portion.protein)) г")
            nutritionRow(title: "Жиры", v100: "\(formatMacro(per100.fat)) г", vPortion: "\(formatMacro(portion.fat)) г")
            nutritionRow(title: "Углеводы", v100: "\(formatMacro(per100.carbs)) г", vPortion: "\(formatMacro(portion.carbs)) г")
        }
        .padding(16)
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 18))
    }
    
    private func nutritionRow(title: String, v100: String, vPortion: String, isBold: Bool = false) -> some View {
        HStack {
            Text(title)
                .font(isBold ? .appBold(of: 14) : .appMedium(of: 14))
                .foregroundStyle(.textPrimary)
            Spacer()
            Text(v100)
                .font(.appMedium(of: 13))
                .foregroundStyle(.textSecondary)
                .frame(width: 64, alignment: .trailing)
            Text(vPortion)
                .font(.appBold(of: 14))
                .foregroundStyle(.textPrimary)
                .frame(width: 72, alignment: .trailing)
        }
    }
    
    private func formatMacro(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0
        ? String(format: "%.0f", value)
        : String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
    }
    
    private var portionControlSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Порция")
                .font(.appBold(of: 14))
                .foregroundStyle(.textPrimary)
            
            HStack(spacing: 6) {
                ForEach(PortionUnit.allCases, id: \.self) { unit in
                    let isSelected = viewModel.selectedUnit == unit
                    Button {
                        viewModel.selectUnit(unit)
                    } label: {
                        Text(unit.title)
                            .font(.appSemiBold(of: 13))
                            .foregroundStyle(isSelected ? .textPrimary : .textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(isSelected ? Color(.bgSurface) : Color.clear, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 12))
            
            HStack {
                stepperButton(symbol: "minus") { viewModel.decrementAmount() }
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("\(viewModel.amountValue)")
                        .font(.displayBold(of: 24))
                        .foregroundStyle(.textPrimary)
                        .monospacedDigit()
                    Text(viewModel.unitShortTitle)
                        .font(.appMedium(of: 14))
                        .foregroundStyle(.textTertiary)
                }
                Spacer()
                stepperButton(symbol: "plus") { viewModel.incrementAmount() }
            }
            .padding(8)
            .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 16))
        }
    }
    
    private func stepperButton(symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.textPrimary)
                .frame(width: 40, height: 40)
                .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
    
    private var mealTypeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Приём пищи")
                .font(.appBold(of: 14))
                .foregroundStyle(.textPrimary)
            
            HStack(spacing: 8) {
                ForEach(MealType.allCases, id: \.self) { type in
                    let isSelected = viewModel.selectedMealType == type
                    Button {
                        viewModel.selectedMealType = type
                    } label: {
                        Text(type.title)
                            .font(.appSemiBold(of: 13))
                            .foregroundStyle(isSelected ? Color(.brandPrimary) : .textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(Color(.bgSurface), in: Capsule())
                            .overlay {
                                Capsule()
                                    .stroke(isSelected ? Color(.brandPrimary) : Color.gray.opacity(0.2), lineWidth: 1.5)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    private var bottomAddButton: some View {
        Button {
            Task { await viewModel.addToDiary() }
        } label: {
            Group {
                if viewModel.isSaving {
                    ProgressView().tint(.white)
                } else {
                    Text("Добавить в \(viewModel.selectedMealType.title) · \(viewModel.currentNutrients.kcal) ккал")
                        .font(.appBold(of: 16))
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(Color(.brandPrimary), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .disabled(viewModel.isSaving)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(.bgPrimary))
    }
}
