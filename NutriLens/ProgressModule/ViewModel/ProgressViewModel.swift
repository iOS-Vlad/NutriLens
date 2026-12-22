//
//  ProgressViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.12.2026.
//

import SwiftUI
import Combine

@MainActor
final class ProgressViewModel: ObservableObject {
    
    private let firebaseManager: FirebaseManagerProtocol
    
    init(firebaseManager: FirebaseManagerProtocol? = nil) {
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
    }
    
    @Published var selectedPeriod: ProgressPeriod = .week
    @Published private(set) var userProfile: UserProfile?
    @Published private(set) var streakCount: Int = 0
    @Published private(set) var diaryDays: [DiaryDay] = []
    @Published private(set) var weightLogs: [WeightLogEntry] = []
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    func loadData() async {
        isLoading = true
        errorMessage = nil
        
        let startDate = Calendar.current.date(byAdding: .day, value: -(selectedPeriod.rawValue - 1), to: Date()) ?? Date()
        let startKey = Self.dateKey(for: startDate)
        
        do {
            async let profileTask = firebaseManager.fetchUserProfile()
            async let streakTask = firebaseManager.fetchUserStreak()
            async let daysTask = firebaseManager.fetchDiaryDays(from: startKey)
            async let weightsTask = firebaseManager.fetchWeightLogs(limit: selectedPeriod.rawValue)
            
            let (profile, streak, days, weights) = try await (profileTask, streakTask, daysTask, weightsTask)
            self.userProfile = profile
            self.streakCount = streak
            self.diaryDays = days
            self.weightLogs = weights
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func selectPeriod(_ period: ProgressPeriod) async {
        guard selectedPeriod != period else { return }
        selectedPeriod = period
        await loadData()
    }
    
    func saveWeight(date: Date, weightKg: Double) async {
        let key = Self.dateKey(for: date)
        do {
            try await firebaseManager.saveWeightLog(dateKey: key, weightKg: weightKg)
            await loadData()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    var targetCalories: Int {
        userProfile?.dailyCalories ?? 2000
    }
    
    var activeDaysWithCalories: [DiaryDay] {
        diaryDays.filter { ($0.totals?.kcal ?? 0) > 0 }
    }
    
    var averageCalories: Int {
        let active = activeDaysWithCalories
        guard !active.isEmpty else { return 0 }
        let total = active.reduce(0) { $0 + ($1.totals?.kcal ?? 0) }
        return Int((Double(total) / Double(active.count)).rounded())
    }
    
    var calorieDeviationText: String? {
        guard averageCalories > 0, targetCalories > 0 else { return nil }
        let diff = Double(averageCalories - targetCalories) / Double(targetCalories) * 100.0
        let rounded = Int(diff.rounded())
        if rounded == 0 { return "в пределах нормы" }
        return rounded > 0 ? "+\(rounded)% от нормы" : "\(rounded)% от нормы"
    }
    
    var caloriePoints: [DailyCaloriePoint] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let daysMap = Dictionary(uniqueKeysWithValues: diaryDays.map { ($0.date, $0.totals?.kcal ?? 0) })
        
        let halfSpan = selectedPeriod.rawValue / 2
        let startOffset = -halfSpan
        let endOffset = selectedPeriod.rawValue - halfSpan - 1
        
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = selectedPeriod == .week ? "EE" : "dd.MM"
        
        return (startOffset...endOffset).compactMap { offset -> DailyCaloriePoint? in
            guard let date = calendar.date(byAdding: .day, value: offset, to: today) else { return nil }
            let key = Self.dateKey(for: date)
            let kcal = daysMap[key] ?? 0
            let rawLabel = formatter.string(from: date).replacingOccurrences(of: ".", with: "")
            let label = selectedPeriod == .week ? rawLabel.capitalized : formatter.string(from: date)
            return DailyCaloriePoint(date: date, shortLabel: label, kcal: kcal)
        }
    }
    
    var currentWeight: Double {
        weightLogs.last?.weightKg ?? userProfile?.currentWeightKg ?? 70.0
    }
    
    var targetWeight: Double {
        userProfile?.targetWeightKg ?? currentWeight
    }
    
    var weightSubtitleText: String {
        let targetStr = formatWeight(targetWeight)
        guard weightLogs.count >= 2,
              let first = weightLogs.first?.weightKg,
              let last = weightLogs.last?.weightKg else {
            return "цель \(targetStr) кг"
        }
        let delta = ((last - first) * 10).rounded() / 10.0
        let sign = delta > 0 ? "+" : ""
        let periodLabel = selectedPeriod == .week ? "за неделю" : "за \(selectedPeriod.rawValue) дн."
        return "\(sign)\(formatWeight(delta)) кг \(periodLabel) · цель \(targetStr)"
    }
    
    var macroPercentages: (protein: Int, fat: Int, carbs: Int) {
        let active = activeDaysWithCalories
        guard !active.isEmpty else { return (30, 30, 40) }
        
        let pKcal = active.reduce(0.0) { $0 + ($1.totals?.protein ?? 0) * 4.0 }
        let fKcal = active.reduce(0.0) { $0 + ($1.totals?.fat ?? 0) * 9.0 }
        let cKcal = active.reduce(0.0) { $0 + ($1.totals?.carbs ?? 0) * 4.0 }
        let total = pKcal + fKcal + cKcal
        
        guard total > 0 else { return (30, 30, 40) }
        let pPct = Int((pKcal / total * 100).rounded())
        let fPct = Int((fKcal / total * 100).rounded())
        let cPct = max(0, 100 - pPct - fPct)
        return (pPct, fPct, cPct)
    }
    
    var achievements: [AchievementItem] {
        let waterDaysCount = diaryDays.filter { ($0.waterMl ?? 0) >= 1500 }.count
        let reachedWeightGoal = abs(currentWeight - targetWeight) <= 0.5 && userProfile != nil
        
        return [
            AchievementItem(id: "streak_7", title: "7 дней подряд", icon: "flame.fill", colorHex: "FF7A00", isUnlocked: streakCount >= 7),
            AchievementItem(id: "first_entry", title: "Первая запись", icon: "leaf.fill", colorHex: "8B5CF6", isUnlocked: !activeDaysWithCalories.isEmpty),
            AchievementItem(id: "water_5", title: "Вода 5 дней", icon: "drop.fill", colorHex: "0EA5E9", isUnlocked: waterDaysCount >= 5),
            AchievementItem(id: "scans_100", title: "100 сканов", icon: "barcode.viewfinder", colorHex: "10B981", isUnlocked: false),
            AchievementItem(id: "weight_goal", title: "Цель по весу", icon: "checkmark.seal.fill", colorHex: "F59E0B", isUnlocked: reachedWeightGoal),
            AchievementItem(id: "recipes_10", title: "10 рецептов", icon: "fork.knife", colorHex: "EC4899", isUnlocked: false)
        ]
    }
    
    var unlockedAchievementsCount: Int {
        achievements.filter { $0.isUnlocked }.count
    }
    
    func formatCalories(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
    
    func formatWeight(_ value: Double) -> String {
        String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
    }
    
    private static func dateKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}

