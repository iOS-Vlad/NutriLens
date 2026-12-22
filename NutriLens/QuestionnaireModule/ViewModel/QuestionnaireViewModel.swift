//
//  QuestionnaireViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 24.11.2026.
//

import SwiftUI
import Combine

@MainActor
final class QuestionnaireViewModel: ObservableObject {
    
    private let firebaseManager: FirebaseManagerProtocol
    init(firebaseManager: FirebaseManagerProtocol? = nil) {
        self.firebaseManager = firebaseManager ?? FirebaseManager.shared
    }
    
    @Published var currentStep: Int = 0
    let totalSteps: Int = 4
    
    @Published var selectedGender: Gender = .male
    @Published var age: Int? = nil
    @Published var heightCm: Int? = nil
    @Published var currentWeightKg: Double? = nil
    @Published var selectedActivity: ActivityLevel = .light
    @Published var selectedGoal: FitnessGoal = .lose {
        didSet {
            adjustTargetWeightForGoal()
        }
    }
    @Published var targetWeightKg: Double = 65.0
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var calculatedProfile: UserProfile?
    
    var progress: Double {
        Double(currentStep + 1) / Double(totalSteps)
    }
    
    var stepCounterText: String {
        "\(currentStep + 1) / \(totalSteps)"
    }
    
    var isLastStep: Bool {
        currentStep == totalSteps - 1
    }
    
    var nextButtonTitle: String {
        isLastStep ? L10n.Questionnaire.Title.button : L10n.Questionnaire.Button.next
    }
    
    var isCurrentStepValid: Bool {
        switch currentStep {
        case 1:
            return age != nil && heightCm != nil && currentWeightKg != nil
        default:
            return true
        }
    }
    
    var ageValue: String {
        guard let age else { return "—" }
        return "\(age)"
    }
    
    var ageUnit: String {
        guard let age else { return L10n.Questionnaire.years }
        let remainder100 = age % 100
        let remainder10 = age % 10
        if remainder100 >= 11 && remainder100 <= 14 { return L10n.Questionnaire.years }
        if remainder10 == 1 { return L10n.Questionnaire.year1 }
        if remainder10 >= 2 && remainder10 <= 4 { return L10n.Questionnaire.year2 }
        return L10n.Questionnaire.years
    }
    
    var heightValue: String {
        guard let heightCm else { return "—" }
        return "\(heightCm)"
    }
    
    var heightUnit: String { L10n.Questionnaire.Height.unit }
    
    var currentWeightValue: String {
        guard let currentWeightKg else { return "—" }
        return String(format: "%.1f", currentWeightKg).replacingOccurrences(of: ".", with: ",")
    }
    
    var currentWeightUnit: String { L10n.Questionnaire.Weight.unit }
    
    private var safeWeight: Double {
        currentWeightKg ?? 70.0
    }
    
    var targetWeightFormatted: String {
        "\(formatNumber(targetWeightKg)) \(L10n.Questionnaire.Weight.unit)"
    }
    
    var weightSliderRange: ClosedRange<Double> {
        switch selectedGoal {
        case .lose:
            let minWeight = max(40.0, (safeWeight - 30.0).rounded())
            let maxWeight = max(minWeight + 1.0, (safeWeight - 1.0).rounded())
            return minWeight...maxWeight
        case .maintain:
            return safeWeight...safeWeight
        case .gain:
            let minWeight = (safeWeight + 1.0).rounded()
            let maxWeight = (safeWeight + 30.0).rounded()
            return minWeight...maxWeight
        }
    }
    
    var weightDifferenceText: String {
        let unit = L10n.Questionnaire.Weight.unit
        let diff = targetWeightKg - safeWeight
        if abs(diff) < 0.1 { return "0 \(unit)" }
        let formatted = formatNumber(abs(diff))
        return diff < 0 ? "-\(formatted) \(unit)" : "+\(formatted) \(unit)"
    }
    
    var estimatedWeeks: Int {
        let diff = abs(targetWeightKg - safeWeight)
        return max(1, Int((diff / 0.5).rounded()))
    }
    
    func changeAge(by delta: Int) {
        let base = age ?? 25
        age = min(100, max(14, base + delta))
    }
    
    func changeHeight(by delta: Int) {
        let base = heightCm ?? 170
        heightCm = min(230, max(120, base + delta))
    }
    
    func changeCurrentWeight(by delta: Double) {
        let base = currentWeightKg ?? 70.0
        let updated = ((base + delta) * 10).rounded() / 10
        currentWeightKg = min(250.0, max(35.0, updated))
        adjustTargetWeightForGoal()
    }
    
    private func adjustTargetWeightForGoal() {
        switch selectedGoal {
        case .lose:
            let suggested = max(40.0, safeWeight - 5.0)
            targetWeightKg = min(weightSliderRange.upperBound, max(weightSliderRange.lowerBound, suggested.rounded()))
        case .maintain:
            targetWeightKg = safeWeight
        case .gain:
            let suggested = safeWeight + 5.0
            targetWeightKg = min(weightSliderRange.upperBound, max(weightSliderRange.lowerBound, suggested.rounded()))
        }
    }
    
    func goBack() {
        if currentStep > 0 {
            currentStep -= 1
        }
    }
    
    func goNextOrComplete() {
        guard isCurrentStepValid else { return }
        if currentStep < totalSteps - 1 {
            currentStep += 1
        } else {
            calculateAndSaveProfile()
        }
    }
    
    private func calculateAndSaveProfile() {
        guard let age, let heightCm, let currentWeightKg else { return }
        
        let profile = UserProfile.calculate(
            gender: selectedGender,
            age: age,
            heightCm: heightCm,
            currentWeightKg: currentWeightKg,
            activityLevel: selectedActivity,
            goal: selectedGoal,
            targetWeightKg: targetWeightKg
        )
        isLoading = true
        errorMessage = nil
        Task {
            do {
                try await firebaseManager.saveUserProfile(profile)
                calculatedProfile = profile
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
    
    private func formatNumber(_ value: Double) -> String {
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(value))"
        }
        return String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
    }
}
