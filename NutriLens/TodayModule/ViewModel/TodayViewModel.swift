//
//  TodayViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 16.12.2026.
//

import SwiftUI
import Combine

@MainActor
final class TodayViewModel: ObservableObject {
    
    private let firebaseManager: FirebaseManagerProtocol
    
    init(firebaseManager: FirebaseManagerProtocol? = nil) {
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
        self.weekDays = Self.generateCurrentWeek()
    }
    
    @Published var selectedDate: Date = Date()
    @Published private(set) var weekDays: [Date] = []
    @Published private(set) var scrollToSelectedTrigger = UUID()
    
    @Published private(set) var userProfile: UserProfile?
    @Published private(set) var streakCount: Int = 0
    @Published private(set) var diaryDay: DiaryDay?
    @Published private(set) var mealEntries: [MealEntry] = []
    @Published private(set) var remoteDailyTip: [String] = []
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    var headerDateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EEEE, d MMMM"
        return formatter.string(from: selectedDate).uppercased()
    }
    
    var headerMainTitle: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(selectedDate) {
            return L10n.Today.Title.today
        } else if calendar.isDateInYesterday(selectedDate) {
            return L10n.Today.Title.yesterday
        } else if calendar.isDateInTomorrow(selectedDate) {
            return L10n.Today.Title.tomorrow
        } else {
            let formatter = DateFormatter()
            formatter.locale = Locale.current
            formatter.dateFormat = "d MMMM"
            return formatter.string(from: selectedDate)
        }
    }
    
    var selectedDateKey: String {
        Self.dateKey(from: selectedDate)
    }
    
    func isSameDay(_ date1: Date, _ date2: Date) -> Bool {
        Calendar.current.isDate(date1, inSameDayAs: date2)
    }
    
    func weekdayShortName(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "EE"
        return formatter.string(from: date).capitalized
    }
    
    func dayNumber(for date: Date) -> String {
        "\(Calendar.current.component(.day, from: date))"
    }
    
    var targetCalories: Int { userProfile?.dailyCalories ?? 2000 }
    
    var consumedCalories: Int {
        diaryDay?.totals?.kcal ?? mealEntries.reduce(0) { $0 + $1.nutrients.kcal }
    }
    
    var remainingCalories: Int {
        max(0, targetCalories - consumedCalories)
    }
    
    var calorieProgress: Double {
        guard targetCalories > 0 else { return 0 }
        return min(1.0, Double(consumedCalories) / Double(targetCalories))
    }
    
    var consumedProtein: Int {
        Int((diaryDay?.totals?.protein ?? mealEntries.reduce(0) { $0 + $1.nutrients.protein }).rounded())
    }
    var targetProtein: Int { userProfile?.proteinGrams ?? 150 }
    var proteinProgress: Double {
        guard targetProtein > 0 else { return 0 }
        return min(1.0, Double(consumedProtein) / Double(targetProtein))
    }
    
    var consumedFat: Int {
        Int((diaryDay?.totals?.fat ?? mealEntries.reduce(0) { $0 + $1.nutrients.fat }).rounded())
    }
    var targetFat: Int { userProfile?.fatGrams ?? 65 }
    var fatProgress: Double {
        guard targetFat > 0 else { return 0 }
        return min(1.0, Double(consumedFat) / Double(targetFat))
    }
    
    var consumedCarbs: Int {
        Int((diaryDay?.totals?.carbs ?? mealEntries.reduce(0) { $0 + $1.nutrients.carbs }).rounded())
    }
    var targetCarbs: Int { userProfile?.carbsGrams ?? 200 }
    var carbsProgress: Double {
        guard targetCarbs > 0 else { return 0 }
        return min(1.0, Double(consumedCarbs) / Double(targetCarbs))
    }
    
    func formatCalories(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
    
    func loadInitialData() async {
        selectedDate = Date()
        weekDays = Self.generateCurrentWeek()
        scrollToSelectedTrigger = UUID()
        
        isLoading = true
        errorMessage = nil
        
        do {
            async let profileTask = firebaseManager.fetchUserProfile()
            async let streakTask = firebaseManager.fetchUserStreak()
            async let dayTask = firebaseManager.fetchDiaryDay(dateKey: selectedDateKey)
            async let entriesTask = firebaseManager.fetchMealEntries(dateKey: selectedDateKey)
            async let tipTask = firebaseManager.fetchDailyTip()
            
            let (profile, streak, day, entries, tip) = try await (profileTask, streakTask, dayTask, entriesTask, tipTask)
            self.userProfile = profile
            self.streakCount = streak
            self.diaryDay = day
            self.mealEntries = entries
            self.remoteDailyTip = tip
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func selectDate(_ date: Date) async {
        guard !isSameDay(date, selectedDate) else { return }
        selectedDate = date
        
        do {
            async let dayTask = firebaseManager.fetchDiaryDay(dateKey: selectedDateKey)
            async let entriesTask = firebaseManager.fetchMealEntries(dateKey: selectedDateKey)
            let (day, entries) = try await (dayTask, entriesTask)
            self.diaryDay = day
            self.mealEntries = entries
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func entries(for mealType: MealType) -> [MealEntry] {
        mealEntries.filter { $0.mealType == mealType }
    }
    
    func calories(for mealType: MealType) -> Int {
        entries(for: mealType).reduce(0) { $0 + $1.nutrients.kcal }
    }
    
    func mealSummaryText(for mealType: MealType) -> String {
        let items = entries(for: mealType)
        let kcal = calories(for: mealType)
        guard !items.isEmpty else {
            return "\(kcal) ккал"
        }
        return "\(formatCalories(kcal)) ккал · \(items.count) \(pluralizeProducts(items.count))"
    }
    
    private func pluralizeProducts(_ count: Int) -> String {
        let mod10 = count % 10
        let mod100 = count % 100
        if mod10 == 1 && mod100 != 11 { return "продукт" }
        if (2...4).contains(mod10) && !(12...14).contains(mod100) { return "продукта" }
        return "продуктов"
    }
    
    func deleteEntry(_ entry: MealEntry) async {
        do {
            try await firebaseManager.deleteMealEntry(entry, dateKey: selectedDateKey)
            await reloadCurrentDay()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func reloadCurrentDay() async {
        do {
            async let dayTask = firebaseManager.fetchDiaryDay(dateKey: selectedDateKey)
            async let entriesTask = firebaseManager.fetchMealEntries(dateKey: selectedDateKey)
            let (day, entries) = try await (dayTask, entriesTask)
            self.diaryDay = day
            self.mealEntries = entries
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    var consumedWaterMl: Int {
        diaryDay?.waterMl ?? 0
    }
    
    var targetWaterMl: Int {
        let liters = userProfile?.waterLiters ?? 2.0
        return Int((liters * 1000).rounded())
    }
    
    var totalWaterGlasses: Int {
        max(6, Int((Double(targetWaterMl) / 250.0).rounded()))
    }
    
    var filledWaterGlasses: Int {
        consumedWaterMl / 250
    }
    
    func toggleWaterGlass(at index: Int) async {
        let newGlassesCount = (index + 1 == filledWaterGlasses) ? index : (index + 1)
        let newWaterMl = max(0, newGlassesCount * 250)
        
        let currentTotals = diaryDay?.totals ?? Nutrients(
            kcal: consumedCalories,
            protein: Double(consumedProtein),
            fat: Double(consumedFat),
            carbs: Double(consumedCarbs)
        )
        diaryDay = DiaryDay(date: selectedDateKey, waterMl: newWaterMl, totals: currentTotals)
        
        do {
            try await firebaseManager.updateWaterIntake(waterMl: newWaterMl, dateKey: selectedDateKey)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    var dailyTip: String {
        let fallbackTips = [
            "Добавьте белок в завтрак — так сытость сохраняется дольше, а перекусов меньше.",
            "Выпивайте стакан воды за 15–20 минут до основного приёма пищи.",
            "Старайтесь, чтобы половину тарелки в обед и ужин занимали свежие или запечённые овощи.",
            "Медленные углеводы (крупы, цельнозерновой хлеб) дают ровную энергию без резких скачков сахара.",
            "Не пропускайте ужин — лёгкий белок с овощами поможет организму восстановиться за ночь."
        ]
        
        let activeTips = remoteDailyTip.isEmpty ? fallbackTips : remoteDailyTip
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: selectedDate) ?? 0
        return activeTips[dayOfYear % activeTips.count]
    }

    // MARK: - Helpers
    private static func dateKey(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    private static func generateCurrentWeek() -> [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        return (-30...14).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: today)
        }
    }
}

