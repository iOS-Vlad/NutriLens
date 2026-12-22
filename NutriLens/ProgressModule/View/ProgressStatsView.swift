//
//  ProgressStatsView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.12.2026.
//

import SwiftUI
import Charts

struct ProgressStatsView: View {
    
    @StateObject private var viewModel = ProgressViewModel()
    @State private var showLogWeightSheet = false
    let refreshTrigger: UUID
    
    init(refreshTrigger: UUID = UUID()) {
        self.refreshTrigger = refreshTrigger
    }
    
    var body: some View {
        ZStack {
            Color.bgPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    headerSection
                    periodSegmentedControl
                    caloriesChartCard
                    weightChartCard
                    macrosDistributionCard
                    achievementsSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 96)
            }
            .refreshable {
                await viewModel.loadData()
            }
        }
        .task {
            await viewModel.loadData()
        }
        .onChange(of: refreshTrigger) { _ in
            Task { await viewModel.loadData() }
        }
        .sheet(isPresented: $showLogWeightSheet) {
            LogWeightSheetView(
                currentWeight: viewModel.currentWeight,
                targetWeight: viewModel.targetWeight,
                onSave: { date, weight in
                    await viewModel.saveWeight(date: date, weightKg: weight)
                }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.bgSurface).ignoresSafeArea())
            .presentationDetents([.height(430)])
            .presentationDragIndicator(.visible)
        }
        .alert("Ошибка", isPresented: $viewModel.errorMessage.isNotNil()) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
    
    private var headerSection: some View {
        Text("Прогресс")
            .font(.displayBold(of: 30))
            .foregroundStyle(.textPrimary)
            .padding(.top, 8)
    }
    
    private var periodSegmentedControl: some View {
        HStack(spacing: 4) {
            ForEach(ProgressPeriod.allCases, id: \.self) { period in
                let isSelected = viewModel.selectedPeriod == period
                Button {
                    Task { await viewModel.selectPeriod(period) }
                } label: {
                    Text(period.title)
                        .font(.appSemiBold(of: 13))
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
    }
    
    private var caloriesChartCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("СРЕДНЕЕ В ДЕНЬ")
                        .font(.appBold(of: 10))
                        .foregroundStyle(.textTertiary)
                        .tracking(0.6)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(viewModel.formatCalories(viewModel.averageCalories))
                            .font(.displayBold(of: 28))
                            .foregroundStyle(.textPrimary)
                            .monospacedDigit()
                        
                        Text("ккал")
                            .font(.appSemiBold(of: 14))
                            .foregroundStyle(.textTertiary)
                    }
                }
                
                Spacer()
                
                if let deviation = viewModel.calorieDeviationText {
                    Text(deviation)
                        .font(.appBold(of: 11))
                        .foregroundStyle(Color(.brandPrimary))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color(.brandPrimary).opacity(0.12), in: Capsule())
                }
            }
            
            Chart {
                RuleMark(y: .value("Норма", viewModel.targetCalories))
                    .foregroundStyle(.orange.opacity(0.75))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("норма \(viewModel.formatCalories(viewModel.targetCalories))")
                            .font(.appBold(of: 10))
                            .foregroundStyle(.orange)
                    }
                
                ForEach(viewModel.caloriePoints) { point in
                    BarMark(
                        x: .value("День", point.date, unit: .day),
                        y: .value("Ккал", point.kcal),
                        width: barWidthForCurrentPeriod
                    )
                    .foregroundStyle(point.kcal > viewModel.targetCalories ? Color.orange : Color(.brandPrimary))
                    .cornerRadius(viewModel.selectedPeriod == .week ? 6 : 2)
                }
            }
            .frame(height: 165)
            .chartYAxis(.hidden)
            .chartXAxis {
                if viewModel.selectedPeriod == .week {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(
                            format: .dateTime.weekday(.abbreviated).locale(Locale(identifier: "ru_RU")),
                            centered: true
                        )
                        .font(.appMedium(of: 11))
                        .foregroundStyle(.textTertiary)
                    }
                } else {
                    AxisMarks(values: centeredAxisDates) { _ in
                        AxisValueLabel(
                            format: .dateTime.day(.twoDigits).month(.twoDigits),
                            centered: true
                        )
                        .font(.appMedium(of: 10))
                        .foregroundStyle(.textTertiary)
                    }
                }
            }
        }
        .padding(18)
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private var barWidthForCurrentPeriod: MarkDimension {
        switch viewModel.selectedPeriod {
        case .week: return 22
        case .month: return 5
        case .quarter: return 2
        }
    }
    
    private var centeredAxisDates: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let step = viewModel.selectedPeriod == .month ? 7 : 21
        return [-2 * step, -step, 0, step, 2 * step].compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: today)
        }
    }
    
    private var weightChartCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ВЕС")
                        .font(.appBold(of: 10))
                        .foregroundStyle(.textTertiary)
                        .tracking(0.6)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(viewModel.formatWeight(viewModel.currentWeight))
                            .font(.displayBold(of: 28))
                            .foregroundStyle(.textPrimary)
                            .monospacedDigit()
                        Text("кг")
                            .font(.appSemiBold(of: 14))
                            .foregroundStyle(.textTertiary)
                    }
                    Text(viewModel.weightSubtitleText)
                        .font(.appMedium(of: 12))
                        .foregroundStyle(Color(.brandPrimary))
                }
                
                Spacer()
                
                Button {
                    showLogWeightSheet = true
                } label: {
                    HStack(spacing: 5) {
                        Image(symbol: .plus)
                            .font(.system(size: 12, weight: .bold))
                        Text("Записать")
                            .font(.appBold(of: 13))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 9)
                    .background(Color(.brandPrimary), in: Capsule())
                }
                .buttonStyle(.plain)
            }
            
            if viewModel.weightLogs.isEmpty {
                Text("Нажмите «+ Записать», чтобы отслеживать динамику веса на графике")
                    .font(.appMedium(of: 13))
                    .foregroundStyle(.textTertiary)
                    .padding(.vertical, 8)
            } else {
                Chart(viewModel.weightLogs) { entry in
                    LineMark(
                        x: .value("Дата", entry.date),
                        y: .value("Вес", entry.weightKg)
                    )
                    .foregroundStyle(Color(.brandPrimary))
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                    
                    PointMark(
                        x: .value("Дата", entry.date),
                        y: .value("Вес", entry.weightKg)
                    )
                    .foregroundStyle(Color(.brandPrimary))
                }
                .frame(height: 85)
                .chartYScale(domain: .automatic(includesZero: false))
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
            }
        }
        .padding(18)
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private var macrosDistributionCard: some View {
        let macros = viewModel.macroPercentages
        let proteinFraction = Double(macros.protein) / 100.0
        let fatFraction = Double(macros.fat) / 100.0
        
        return HStack(spacing: 22) {
            ZStack {
                Circle()
                    .stroke(Color.blue, lineWidth: 16)
                
                Circle()
                    .trim(from: 0, to: proteinFraction + fatFraction)
                    .stroke(Color.orange, lineWidth: 16)
                    .rotationEffect(.degrees(-90))
                
                Circle()
                    .trim(from: 0, to: proteinFraction)
                    .stroke(Color.pink, lineWidth: 16)
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 96, height: 96)
            .padding(8)
            
            VStack(alignment: .leading, spacing: 10) {
                Text("СРЕДНИЕ БЖУ")
                    .font(.appBold(of: 10))
                    .foregroundStyle(.textTertiary)
                    .tracking(0.6)
                
                macroLegendRow(color: .pink, title: "Белки", percent: macros.protein)
                macroLegendRow(color: .orange, title: "Жиры", percent: macros.fat)
                macroLegendRow(color: .blue, title: "Углеводы", percent: macros.carbs)
            }
        }
        .padding(18)
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private func macroLegendRow(color: Color, title: String, percent: Int) -> some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(title)
                .font(.appMedium(of: 13))
                .foregroundStyle(.textSecondary)
            
            Spacer()
            
            Text("\(percent)%")
                .font(.appBold(of: 13))
                .foregroundStyle(.textPrimary)
                .monospacedDigit()
        }
    }
    
    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Достижения")
                    .font(.displayBold(of: 20))
                    .foregroundStyle(.textPrimary)
                
                Spacer()
                
                Text("\(viewModel.unlockedAchievementsCount) из \(viewModel.achievements.count)")
                    .font(.appMedium(of: 13))
                    .foregroundStyle(.textTertiary)
            }
            
            let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(viewModel.achievements) { item in
                    achievementBadge(item)
                }
            }
            .padding(18)
            .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
        }
    }
    
    private func achievementBadge(_ item: AchievementItem) -> some View {
        let accent = item.isUnlocked ? badgeColor(for: item.id) : Color.gray.opacity(0.45)
        
        return VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.14))
                    .frame(width: 56, height: 56)
                
                Circle()
                    .stroke(accent.opacity(0.45), lineWidth: 2)
                    .frame(width: 46, height: 46)
                
                Image(systemName: item.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(accent)
            }
            Text(item.title)
                .font(.appSemiBold(of: 11))
                .foregroundStyle(item.isUnlocked ? .textPrimary : .textTertiary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .opacity(item.isUnlocked ? 1.0 : 0.65)
    }
    
    private func badgeColor(for id: String) -> Color {
        switch id {
        case "streak_7": return .orange
        case "first_entry": return .purple
        case "water_5": return .blue
        case "scans_100": return Color(.brandPrimary)
        case "weight_goal": return .yellow
        default: return .pink
        }
    }
}

