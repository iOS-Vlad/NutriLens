//
//  TodayView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 16.12.2026.
//

import SwiftUI

struct TodayView: View {
    
    @StateObject private var viewModel = TodayViewModel()
    let refreshTrigger: UUID
    let onAddProductTap: () -> Void
    
    init(refreshTrigger: UUID = UUID(), onAddProductTap: @escaping () -> Void = {}) {
        self.refreshTrigger = refreshTrigger
        self.onAddProductTap = onAddProductTap
    }
    
    var body: some View {
        ZStack {
            Color.bgPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    headerSection.padding(.top, 8)
                    weekCalendarSection
                    calorieSummaryCard
                    mealsSection
                    waterCardSection
                    dailyTipCardSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
            .refreshable {
                await viewModel.loadInitialData()
            }
        }
        .task {
            await viewModel.loadInitialData()
        }
        .onChange(of: refreshTrigger) { _ in
            Task { await viewModel.loadInitialData() }
        }
        .alert("Ошибка загрузки", isPresented: $viewModel.errorMessage.isNotNil()) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
    
    // MARK: - 1. Шапка экрана
    
    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.headerDateText)
                    .font(.appSemiBold(of: 11))
                    .foregroundStyle(.textTertiary)
                    .tracking(0.6)
                
                Text(viewModel.headerMainTitle)
                    .font(.displayBold(of: 30))
                    .foregroundStyle(.textPrimary)
                    .tracking(-0.3)
            }
            
            Spacer()
            
            HStack(spacing: 6) {
                Image(symbol: .flameFill)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.orange)
                
                Text("\(viewModel.streakCount)")
                    .font(.appBold(of: 14))
                    .foregroundStyle(.textPrimary)
                    .monospacedDigit()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.bgSurface), in: Capsule())
            .overlay {
                Capsule().stroke(Color.gray.opacity(0.15), lineWidth: 1)
            }
        }
    }
    
    // MARK: - 2. Горизонтальный календарь
    
    private var weekCalendarSection: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(viewModel.weekDays, id: \.self) { date in
                        dayCell(for: date)
                            .id(Calendar.current.startOfDay(for: date))
                    }
                }
                .padding(.vertical, 2)
            }
            .onAppear {
                proxy.scrollTo(Calendar.current.startOfDay(for: viewModel.selectedDate), anchor: .center)
            }
            .onChange(of: viewModel.selectedDate) { newDate in
                withAnimation(.easeInOut(duration: 0.25)) {
                    proxy.scrollTo(Calendar.current.startOfDay(for: newDate), anchor: .center)
                }
            }
            .onChange(of: viewModel.scrollToSelectedTrigger) { _ in
                withAnimation(.easeInOut(duration: 0.25)) {
                    proxy.scrollTo(Calendar.current.startOfDay(for: viewModel.selectedDate), anchor: .center)
                }
            }
        }
    }
    
    private func dayCell(for date: Date) -> some View {
        let isSelected = viewModel.isSameDay(date, viewModel.selectedDate)
        let isPastOrToday = Calendar.current.startOfDay(for: date) <= Calendar.current.startOfDay(for: Date())
        
        return Button {
            Task { await viewModel.selectDate(date) }
        } label: {
            VStack(spacing: 6) {
                Text(viewModel.weekdayShortName(for: date))
                    .font(.appSemiBold(of: 11))
                    .foregroundStyle(isSelected ? .white.opacity(0.9) : .textTertiary)
                
                Text(viewModel.dayNumber(for: date))
                    .font(.appBold(of: 16))
                    .foregroundStyle(isSelected ? .white : .textPrimary)
                    .monospacedDigit()
                
                Circle()
                    .fill(isPastOrToday ? (isSelected ? .white : Color(.brandPrimary)) : .clear)
                    .frame(width: 4, height: 4)
            }
            .frame(width: 44)
            .padding(.vertical, 10)
            .background(isSelected ? Color(.brandPrimary) : Color.clear, in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 3. Карточка сводки калорий и БЖУ
    
    private var calorieSummaryCard: some View {
        VStack(spacing: 20) {
            HStack(spacing: 20) {
                ZStack {
                    Circle()
                        .stroke(Color(.ringTrack), lineWidth: 12)
                        .frame(width: 132, height: 132)
                    
                    Circle()
                        .trim(from: 0, to: viewModel.calorieProgress)
                        .stroke(Color(.brandPrimary), style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .frame(width: 132, height: 132)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 0.5), value: viewModel.calorieProgress)
                    
                    Circle()
                        .fill(Color(.brandPrimary))
                        .frame(width: 12, height: 12)
                        .offset(y: -66)
                    
                    VStack(spacing: 2) {
                        Text(viewModel.formatCalories(viewModel.consumedCalories))
                            .font(.displayBold(of: 28))
                            .foregroundStyle(.textPrimary)
                            .monospacedDigit()
                        
                        Text(L10n.Today.Calories.outOf(viewModel.formatCalories(viewModel.targetCalories)))
                            .font(.appMedium(of: 11))
                            .foregroundStyle(.textTertiary)
                    }
                }
                
                VStack(alignment: .leading, spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ОСТАЛОСЬ")
                            .font(.appBold(of: 11))
                            .foregroundStyle(.textTertiary)
                            .tracking(0.6)
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(viewModel.formatCalories(viewModel.remainingCalories))
                                .font(.displayBold(of: 26))
                                .foregroundStyle(.orange)
                                .monospacedDigit()
                            
                            Text("ккал")
                                .font(.appSemiBold(of: 14))
                                .foregroundStyle(.textTertiary)
                        }
                    }
                    
                    Divider()
                    
                    HStack(spacing: 6) {
                        Image(symbol: .boltFill)
                            .font(.system(size: 13))
                            .foregroundStyle(Color(.brandPrimary))
                        
                        Text(L10n.Today.Calories.norm(viewModel.formatCalories(viewModel.targetCalories)))
                            .font(.appMedium(of: 13))
                            .foregroundStyle(.textSecondary)
                    }
                }
                Spacer(minLength: 0)
            }
            
            HStack(spacing: 12) {
                macroProgressBar(title: "Белки", consumed: viewModel.consumedProtein, target: viewModel.targetProtein, progress: viewModel.proteinProgress, color: .blue)
                macroProgressBar(title: "Жиры", consumed: viewModel.consumedFat, target: viewModel.targetFat, progress: viewModel.fatProgress, color: .orange)
                macroProgressBar(title: "Углеводы", consumed: viewModel.consumedCarbs, target: viewModel.targetCarbs, progress: viewModel.carbsProgress, color: .purple)
            }
        }
        .padding(18)
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private func macroProgressBar(title: String, consumed: Int, target: Int, progress: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.appSemiBold(of: 12))
                .foregroundStyle(.textSecondary)
            
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(.ringTrack)).frame(height: 6)
                    Capsule().fill(color).frame(width: geo.size.width * progress, height: 6)
                        .animation(.easeOut(duration: 0.4), value: progress)
                }
            }
            .frame(height: 6)
            
            Text(L10n.Today.Macros.progress(consumed, target))
                .font(.appSemiBold(of: 11))
                .foregroundStyle(.textTertiary)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
    }

    
    // MARK: - 4. Карточка дневника или пустого состояния
    
    @ViewBuilder
    private var mealsSection: some View {
        if viewModel.mealEntries.isEmpty {
            emptyDayCard
        } else {
            VStack(spacing: 14) {
                ForEach(MealType.allCases, id: \.self) { mealType in
                    mealTypeCard(for: mealType)
                }
            }
        }
    }
    
    private var emptyDayCard: some View {
        VStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color(.bgInput))
                    .frame(width: 64, height: 64)
                Image(.emptyDiary)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(.textTertiary)
            }
            
            VStack(spacing: 6) {
                Text(L10n.Today.Day.empty)
                    .font(.displayBold(of: 18))
                    .foregroundStyle(.textPrimary)
                Text(L10n.Today.Subtitle.Day.empty)
                    .font(.appMedium(of: 14))
                    .foregroundStyle(.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .lineSpacing(0.6)
            }
            
            Button(action: onAddProductTap) {
                HStack(spacing: 6) {
                    Image(symbol: .plus)
                        .font(.system(size: 13, weight: .bold))
                    Text(L10n.Today.Add.product)
                        .font(.appBold(of: 14))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    Color(.brandPrimary),
                    in: RoundedRectangle(cornerRadius: 14)
                )
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .padding(.horizontal, 16)
        .background(
            Color(.bgSurface),
            in: RoundedRectangle(cornerRadius: 22)
        )
    }
    
    private func mealTypeCard(for mealType: MealType) -> some View {
        let entries = viewModel.entries(for: mealType)
        
        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: mealIconName(for: mealType))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(mealIconColor(for: mealType))
                    .frame(width: 38, height: 38)
                    .background(mealIconColor(for: mealType).opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(mealType.title)
                        .font(.displayBold(of: 16))
                        .foregroundStyle(.textPrimary)
                    
                    Text(viewModel.mealSummaryText(for: mealType))
                        .font(.appMedium(of: 12))
                        .foregroundStyle(.textSecondary)
                }
                
                Spacer()
                
                Button(action: onAddProductTap) {
                    Image(symbol: .plus)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color(.brandPrimary))
                        .frame(width: 32, height: 32)
                        .background(Color(.brandPrimary).opacity(0.12), in: Circle())
                }
                .buttonStyle(.plain)
            }
            
            if entries.isEmpty {
                Text("Ещё ничего не добавлено")
                    .font(.appMedium(of: 13))
                    .foregroundStyle(.textTertiary)
                    .padding(.top, 2)
            } else {
                Divider()
                ForEach(entries) { entry in
                    mealEntryRow(entry)
                }
            }
        }
        .padding(16)
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private func mealEntryRow(_ entry: MealEntry) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.name)
                    .font(.appSemiBold(of: 14))
                    .foregroundStyle(.textPrimary)
                    .lineLimit(1)
                
                Text("\(entry.grams) г")
                    .font(.appMedium(of: 12))
                    .foregroundStyle(.textTertiary)
            }
            
            Spacer()
            
            Text(L10n.Today.Meal.calories(entry.nutrients.kcal))
                .font(.appBold(of: 14))
                .foregroundStyle(.textPrimary)
                .monospacedDigit()
            
            Button {
                Task { await viewModel.deleteEntry(entry) }
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 13))
                    .foregroundStyle(.red.opacity(0.75))
                    .padding(6)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 2)
    }
    
    private func mealIconName(for type: MealType) -> String {
        switch type {
        case .breakfast: return "sun.horizon.fill"
        case .lunch: return "fork.knife"
        case .dinner: return "moon.stars.fill"
        case .snack: return "leaf.fill"
        }
    }
    
    private func mealIconColor(for type: MealType) -> Color {
        switch type {
        case .breakfast: return .orange
        case .lunch: return Color(.brandPrimary)
        case .dinner: return .indigo
        case .snack: return .pink
        }
    }
    
    // MARK: - 5. Карточка воды
    
    private var waterCardSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Image(systemName: "drop.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(.blue)
                    .frame(width: 36, height: 36)
                    .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Вода")
                        .font(.displayBold(of: 16))
                        .foregroundStyle(.textPrimary)
                    
                    Text("\(viewModel.formatCalories(viewModel.consumedWaterMl)) / \(viewModel.formatCalories(viewModel.targetWaterMl)) мл")
                        .font(.appMedium(of: 12))
                        .foregroundStyle(.textSecondary)
                        .monospacedDigit()
                }
                
                Spacer()
                
                Text("+250 мл за стакан")
                    .font(.appMedium(of: 11))
                    .foregroundStyle(.textTertiary)
            }
            
            HStack(spacing: 6) {
                ForEach(0..<viewModel.totalWaterGlasses, id: \.self) { index in
                    let isFilled = index < viewModel.filledWaterGlasses
                    Button {
                        Task { await viewModel.toggleWaterGlass(at: index) }
                    } label: {
                        Image(systemName: isFilled ? "cup.and.saucer.fill" : "plus")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(isFilled ? .white : .textTertiary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 34)
                            .background(
                                isFilled ? Color.blue : Color(.bgInput),
                                in: RoundedRectangle(cornerRadius: 8)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(16)
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    // MARK: - 6. Совет дня
    
    private var dailyTipCardSection: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 16))
                .foregroundStyle(.orange)
                .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Совет дня")
                    .font(.appBold(of: 14))
                    .foregroundStyle(.textPrimary)
                
                Text(viewModel.dailyTip)
                    .font(.appMedium(of: 13))
                    .foregroundStyle(.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.brandPrimary).opacity(0.08), in: RoundedRectangle(cornerRadius: 20))
    }
}

#Preview {
    TodayView()
}

