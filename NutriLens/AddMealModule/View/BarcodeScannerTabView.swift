//
//  BarcodeScannerTabView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 20.12.2026.
//

import SwiftUI
import UIKit

struct BarcodeScannerTabView: View {
    
    let onProductFound: (FoodProduct) -> Void
    let onNotFoundCreateCustom: (String) -> Void
    let onNotFoundSearchByName: () -> Void
    
    @State private var isTorchOn = false
    @State private var isSearching = false
    @State private var showManualCodeAlert = false
    @State private var manualBarcodeText = ""
    
    @State private var notFoundBarcode: String?
    @State private var errorMessage: String?
    
    var body: some View {
        ZStack {
            Color.black
            
            BarcodeCameraPreview(
                isTorchOn: $isTorchOn,
                isScanningPaused: isSearching || notFoundBarcode != nil,
                onBarcodeDetected: { code in
                    handleDetectedBarcode(code)
                }
            )
            
            VStack(spacing: 20) {
                Spacer()
                
                scannerFrameOverlay
                
                Text(isSearching ? "Ищем продукт..." : "Наведите камеру на штрихкод")
                    .font(.appSemiBold(of: 14))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(.black.opacity(0.55), in: Capsule())
                
                Spacer()
                
                bottomControlsBar
                    .padding(.bottom, 24)
            }
            
            if isSearching {
                ProgressView()
                    .tint(.white)
                    .scaleEffect(1.3)
                    .padding(24)
                    .background(.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 16))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal, 16)
        .padding(.bottom, 12)
        .alert("Ввести штрихкод", isPresented: $showManualCodeAlert) {
            TextField("Например, 4810268031338", text: $manualBarcodeText)
                .keyboardType(.numberPad)
            Button("Найти") {
                let code = manualBarcodeText
                manualBarcodeText = ""
                handleDetectedBarcode(code)
            }
            Button("Отмена", role: .cancel) { }
        }
        .sheet(item: $notFoundBarcode) { code in
            productNotFoundSheet(barcode: code)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.bgSurface).ignoresSafeArea())
                .presentationDetents([.height(410)])
                .presentationDragIndicator(.visible)
        }
        .alert("Ошибка поиска", isPresented: $errorMessage.isNotNil()) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage ?? "")
        }
    }
    
    private var scannerFrameOverlay: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(.brandPrimary), lineWidth: 3)
                .frame(width: 260, height: 150)
            Rectangle()
                .fill(Color.orange)
                .frame(width: 230, height: 2)
                .shadow(color: .orange, radius: 4)
        }
    }
    
    private var bottomControlsBar: some View {
        HStack(spacing: 36) {
            controlCircleButton(
                icon: isTorchOn ? "flashlight.on.fill" : "flashlight.off.fill",
                title: "Фонарик",
                isActive: isTorchOn
            ) {
                isTorchOn.toggle()
            }
            
            controlCircleButton(
                icon: "keyboard",
                title: "Ввести код",
                isActive: false
            ) {
                showManualCodeAlert = true
            }
        }
    }
    
    private func controlCircleButton(
        icon: String,
        title: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(isActive ? Color(.brandPrimary) : .white)
                    .frame(width: 52, height: 52)
                    .background(isActive ? .white : .white.opacity(0.18), in: Circle())
                Text(title)
                    .font(.appMedium(of: 12))
                    .foregroundStyle(.white)
            }
        }
        .buttonStyle(.plain)
    }
    
    private func productNotFoundSheet(barcode: String) -> some View {
        VStack(spacing: 12) {
            Image(.emptySearch)
                .resizable()
                .scaledToFit()
                .frame(width: 156, height: 156)
                .padding(.top, 12)
            
            VStack(spacing: 8) {
                Text("Продукт не найден")
                    .font(.displayBold(of: 22))
                    .foregroundStyle(.textPrimary)
                Text(LocalizedStringKey("Штрихкода **\(barcode)** нет в Open Food Facts и USDA. Добавьте его — он станет доступен всем."))
                    .font(.appMedium(of: 14))
                    .foregroundStyle(.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .padding(.horizontal, 24)
            }
            
            VStack(spacing: 12) {
                Button {
                    notFoundBarcode = nil
                    onNotFoundCreateCustom(barcode)
                } label: {
                    HStack(spacing: 6) {
                        Image(symbol: .plus)
                            .font(.system(size: 14, weight: .bold))
                        Text("Добавить продукт")
                            .font(.appBold(of: 16))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(Color(.brandPrimary), in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
                
                Button {
                    notFoundBarcode = nil
                    onNotFoundSearchByName()
                } label: {
                    Text("Найти по названию")
                        .font(.appSemiBold(of: 16))
                        .foregroundStyle(Color(.brandPrimary))
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            
            Spacer(minLength: 0)
        }
    }
    
    private func handleDetectedBarcode(_ code: String) {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !isSearching else { return }
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        isSearching = true
        
        Task {
            do {
                if let product = try await FoodSearchService.shared.fetchProductByBarcode(trimmed) {
                    isSearching = false
                    onProductFound(product)
                } else {
                    isSearching = false
                    notFoundBarcode = trimmed
                }
            } catch {
                isSearching = false
                errorMessage = error.localizedDescription
            }
        }
    }
}

extension String: @retroactive Identifiable {
    public var id: String { self }
}

