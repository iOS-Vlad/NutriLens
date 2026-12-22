//
//  BodyMetricCard.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 30.11.2026.
//

import SwiftUI

struct BodyMetricCard: View {
    
    let icon: AppSymbol
    let title: String
    let value: String
    let unit: String
    let isEmpty: Bool
    let onDecrement: () -> Void
    let onIncrement: () -> Void
    
    var body: some View {
        HStack(spacing: 14) {
            iconBadge
            metricInfoSection
            Spacer()
            stepperButtonsSection
        }
        .padding(16)
        .background(
            Color(.bgSurface),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }
    
    private var iconBadge: some View {
        Image(symbol: icon)
            .font(.system(size: 20, weight: .medium))
            .foregroundStyle(Color(.brandPrimary))
            .frame(width: 48, height: 48)
            .background(
                Color(.brandPrimarySoft),
                in: RoundedRectangle(cornerRadius: 14)
            )
    }
    
    private var metricInfoSection: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.appSemiBold(of: 12))
                .foregroundStyle(.textTertiary)
                .tracking(0.2)
            
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.displayBold(of: 26))
                    .foregroundStyle(isEmpty ? .textTertiary : .textPrimary)
                    .monospacedDigit()
                
                if !isEmpty {
                    Text(unit)
                        .font(.appSemiBold(of: 15))
                        .foregroundStyle(.textTertiary)
                }
            }
        }
    }
    
    private var stepperButtonsSection: some View {
        HStack(spacing: 8) {
            stepperButton(systemImage: .minus, action: onDecrement)
            stepperButton(systemImage: .plus, action: onIncrement)
        }
    }
    
    private func stepperButton(systemImage: AppSymbol, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(symbol: systemImage)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.textPrimary)
                .frame(width: 38, height: 38)
                .background(
                    Color(.bgInput),
                    in: RoundedRectangle(cornerRadius: 14)
                )
        }
        .buttonStyle(.plain)
    }
}
