//
//  LogWeightSheetView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.12.2026.
//

import SwiftUI

struct LogWeightSheetView: View {
    
    @Environment(\.dismiss) private var dismiss
    @State private var selectedDate: Date = Date()
    @State private var selectedTenths: Int
    @State private var isSaving: Bool = false
    
    let previousWeight: Double
    let targetWeight: Double
    let onSave: (Date, Double) async -> Void
    
    init(
        currentWeight: Double,
        targetWeight: Double,
        onSave: @escaping (Date, Double) async -> Void
    ) {
        self.previousWeight = currentWeight
        self.targetWeight = targetWeight
        _selectedTenths = State(initialValue: Int((currentWeight * 10).rounded()))
        self.onSave = onSave
    }
    
    private var selectedWeight: Double {
        Double(selectedTenths) / 10.0
    }
    
    private var deltaFromPrevious: Double {
        ((selectedWeight - previousWeight) * 10).rounded() / 10.0
    }
    
    private var remainingToGoal: Double {
        (abs(selectedWeight - targetWeight) * 10).rounded() / 10.0
    }
    
    var body: some View {
        VStack(spacing: 18) {
            headerBar
            datePickerSection
            weightWheelSection
            statusBannerSection
            saveButtonSection
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
    }
    
    private var headerBar: some View {
        HStack {
            Text("Записать вес")
                .font(.displayBold(of: 20))
                .foregroundStyle(.textPrimary)
            
            Spacer()
            
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.textSecondary)
                    .frame(width: 32, height: 32)
                    .background(Color(.bgInput), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 8)
    }
    
    private var datePickerSection: some View {
        HStack(spacing: 10) {
            Image(systemName: "calendar")
                .font(.system(size: 16))
                .foregroundStyle(.textSecondary)
            
            DatePicker(
                "",
                selection: $selectedDate,
                in: ...Date(),
                displayedComponents: .date
            )
            .labelsHidden()
            .environment(\.locale, Locale(identifier: "ru_RU"))
            
            Spacer()
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 14))
    }
    
    private var weightWheelSection: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(.brandPrimary).opacity(0.10))
                .frame(height: 44)
            
            HStack(spacing: 8) {
                Picker("Вес", selection: $selectedTenths) {
                    ForEach(350...2200, id: \.self) { tenths in
                        Text(formatWeight(Double(tenths) / 10.0))
                            .font(.displayBold(of: tenths == selectedTenths ? 26 : 18))
                            .foregroundStyle(tenths == selectedTenths ? .textPrimary : .textTertiary)
                            .tag(tenths)
                    }
                }
                .pickerStyle(.wheel)
                .frame(width: 130, height: 150)
                .clipped()
                Text("кг")
                    .font(.appSemiBold(of: 15))
                    .foregroundStyle(.textTertiary)
            }
        }
    }
    
    private var statusBannerSection: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: deltaFromPrevious <= 0 ? "chart.line.downtrend.xyaxis" : "chart.line.uptrend.xyaxis")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color(.brandPrimary))
                .padding(.top, 2)
            Text(statusBannerText)
                .font(.appMedium(of: 13))
                .foregroundStyle(Color(.brandPrimary))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.brandPrimary).opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
    }
    
    private var saveButtonSection: some View {
        Button {
            Task {
                isSaving = true
                await onSave(selectedDate, selectedWeight)
                isSaving = false
                dismiss()
            }
        } label: {
            Group {
                if isSaving {
                    ProgressView().tint(.white)
                } else {
                    Text("Сохранить")
                        .font(.appBold(of: 16))
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Color(.brandPrimary), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .disabled(isSaving)
    }
    
    private var statusBannerText: String {
        let sign = deltaFromPrevious > 0 ? "+" : ""
        let deltaStr = "\(sign)\(formatWeight(deltaFromPrevious)) кг с прошлой записи."
        if remainingToGoal <= 0.1 {
            return "\(deltaStr) Вы достигли целевого веса!"
        }
        return "\(deltaStr) До цели осталось \(formatWeight(remainingToGoal)) кг"
    }
    
    private func formatWeight(_ value: Double) -> String {
        String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
    }
}

