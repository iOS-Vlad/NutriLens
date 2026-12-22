//
//  AddMealView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import SwiftUI

enum AddMealMode: String, CaseIterable {
    case barcode
    case photo
    case search
    
    var title: String {
        switch self {
        case .barcode: return "Штрихкод"
        case .photo: return "Фото"
        case .search: return "Поиск"
        }
    }
    
    var icon: String {
        switch self {
        case .barcode: return "barcode.viewfinder"
        case .photo: return "camera"
        case .search: return "magnifyingglass"
        }
    }
}

struct AddMealView: View {
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMode: AddMealMode = .barcode
    @State private var selectedMealType: MealType = Self.defaultMealTypeForCurrentHour()
    
    @State private var selectedProduct: FoodProduct?
    @State private var createProductBarcode: String?
    
    let onMealAdded: () -> Void
    
    init(onMealAdded: @escaping () -> Void = {}) {
        self.onMealAdded = onMealAdded
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.bgPrimary.ignoresSafeArea()
                
                VStack(spacing: 14) {
                    headerBar
                    modeSegmentedControl
                    
                    Group {
                        switch selectedMode {
                        case .barcode:
                            BarcodeScannerTabView(
                                onProductFound: { product in
                                    selectedProduct = product
                                },
                                onNotFoundCreateCustom: { barcode in
                                    createProductBarcode = barcode
                                },
                                onNotFoundSearchByName: {
                                    selectedMode = .search
                                }
                            )
                        case .photo:
                            PhotoRecognitionTabView(
                                onConfirmProduct: { product in
                                    selectedProduct = product
                                },
                                onManualSearchTap: {
                                    selectedMode = .search
                                }
                            )
                        case .search:
                            FoodSearchTabView(
                                onSelectProduct: { product in
                                    selectedProduct = product
                                },
                                onCreateCustomTap: {
                                    createProductBarcode = ""
                                }
                            )
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationDestination(isPresented: $selectedProduct.isNotNil()) {
                if let product = selectedProduct {
                    ProductDetailView(
                        product: product,
                        initialMealType: selectedMealType,
                        onProductAdded: {
                            onMealAdded()
                            dismiss()
                        }
                    )
                }
            }
            .navigationDestination(isPresented: $createProductBarcode.isNotNil()) {
                if let barcode = createProductBarcode {
                    CreateProductView(initialBarcode: barcode) { created in
                        selectedProduct = created
                    }
                }
            }
        }
    }
    
    private var headerBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.textPrimary)
                    .frame(width: 34, height: 34)
                    .background(Color(.bgInput), in: Circle())
            }
            
            Spacer()
            
            Menu {
                ForEach(MealType.allCases, id: \.self) { type in
                    Button(type.title) {
                        selectedMealType = type
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text("Добавить в \(selectedMealType.title)")
                        .font(.displayBold(of: 16))
                        .foregroundStyle(.textPrimary)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.textSecondary)
                }
            }
            
            Spacer()
            
            Color.clear.frame(width: 34, height: 34)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
    
    private var modeSegmentedControl: some View {
        HStack(spacing: 4) {
            ForEach(AddMealMode.allCases, id: \.self) { mode in
                let isSelected = selectedMode == mode
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedMode = mode
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: mode.icon)
                            .font(.system(size: 13, weight: .semibold))
                        Text(mode.title)
                            .font(.appSemiBold(of: 13))
                    }
                    .foregroundStyle(isSelected ? .textPrimary : .textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .background(
                        isSelected ? Color(.bgSurface) : Color.clear,
                        in: RoundedRectangle(cornerRadius: 11)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 16)
    }
    
    private static func defaultMealTypeForCurrentHour() -> MealType {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return .breakfast
        case 12..<17: return .lunch
        case 17..<22: return .dinner
        default: return .snack
        }
    }
}

