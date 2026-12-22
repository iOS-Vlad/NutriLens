//
//  CreateProductView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import SwiftUI

struct CreateProductView: View {
    
    @StateObject private var viewModel: CreateProductViewModel
    @Environment(\.dismiss) private var dismiss
    let onProductCreated: (FoodProduct) -> Void
    
    init(initialBarcode: String = "", onProductCreated: @escaping (FoodProduct) -> Void = { _ in }) {
        _viewModel = StateObject(wrappedValue: CreateProductViewModel(initialBarcode: initialBarcode))
        self.onProductCreated = onProductCreated
    }
    
    var body: some View {
        ZStack {
            Color.bgPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                topBar
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 18) {
                        infoBanner
                        mainFieldsSection
                        macrosGridSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 24)
                }
                saveButtonSection
            }
        }
        .navigationBarBackButtonHidden(true)
        .onChange(of: viewModel.createdProduct) { product in
            if let product {
                onProductCreated(product)
                dismiss()
            }
        }
        .alert("Ошибка сохранения", isPresented: $viewModel.errorMessage.isNotNil()) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
    
    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(Color(.bgSurface), in: Circle())
            }
            
            Spacer()
            
            Text("Новый продукт")
                .font(.displayBold(of: 18))
                .foregroundStyle(.textPrimary)
            
            Spacer()
            
            Color.clear.frame(width: 38, height: 38)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
    
    private var infoBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "globe")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(.brandPrimary))
            Text("Продукт сохранится в общей базе и станет доступен всем пользователям NutriLens")
                .font(.appMedium(of: 13))
                .foregroundStyle(Color(.brandPrimary))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.brandPrimary).opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
    }
    
    private var mainFieldsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            inputBlock(title: "Штрихкод", placeholder: "Необязательно", text: $viewModel.barcodeText, keyboard: .numberPad)
            inputBlock(title: "Название", placeholder: "Например, Сырок «Беллакт»", text: $viewModel.nameText)
            inputBlock(title: "Бренд", placeholder: "Необязательно", text: $viewModel.brandText)
        }
    }
    
    private var macrosGridSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("НА 100 Г")
                .font(.appBold(of: 11))
                .foregroundStyle(.textTertiary)
                .tracking(0.6)
            
            HStack(spacing: 12) {
                inputBlock(title: "Ккал", placeholder: "0", text: $viewModel.caloriesText, keyboard: .numberPad)
                inputBlock(title: "Белки, г", placeholder: "0", text: $viewModel.proteinText, keyboard: .decimalPad)
            }
            
            HStack(spacing: 12) {
                inputBlock(title: "Жиры, г", placeholder: "0", text: $viewModel.fatText, keyboard: .decimalPad)
                inputBlock(title: "Углеводы, г", placeholder: "0", text: $viewModel.carbsText, keyboard: .decimalPad)
            }
            Text("Калорийность проверяется: не больше 900 ккал на 100 г")
                .font(.appMedium(of: 12))
                .foregroundStyle(viewModel.isCaloriesOutOfRange ? .stateError : .textTertiary)
        }
    }
    
    private func inputBlock(
        title: String,
        placeholder: String,
        text: Binding<String>,
        keyboard: UIKeyboardType = .default
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.appSemiBold(of: 13))
                .foregroundStyle(.textSecondary)
            
            TextField(placeholder, text: text)
                .font(.appSemiBold(of: 15))
                .foregroundStyle(.textPrimary)
                .keyboardType(keyboard)
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 14))
        }
        .frame(maxWidth: .infinity)
    }
    
    private var saveButtonSection: some View {
        Button {
            Task { await viewModel.saveProduct() }
        } label: {
            Group {
                if viewModel.isSaving {
                    ProgressView().tint(.white)
                } else {
                    Text("Сохранить продукт")
                        .font(.appBold(of: 16))
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                viewModel.isFormValid ? Color(.brandPrimary) : Color.gray.opacity(0.35),
                in: RoundedRectangle(cornerRadius: 16)
            )
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.isFormValid || viewModel.isSaving)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color(.bgPrimary))
    }
}

