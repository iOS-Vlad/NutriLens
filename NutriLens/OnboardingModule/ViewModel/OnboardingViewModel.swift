//
//  OnboardingViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 14.11.2026.
//

import SwiftUI
import Combine

final class OnboardingViewModel: ObservableObject {
    
    @AppStorage("onboardingCondition", store: .standard) var onboardingCondition: OnboardingCondition = .onboardingView
    @Published var currentStep: Int = 0
    
    @Published var onboardingSteps = [
        OnboardingStep(id: 0,
                       image: .onboardingScan,
                       title: L10n.Onboarding.title1,
                       description: L10n.Onboarding.description1),
        OnboardingStep(id: 1,
                       image: .onboardingPhoto,
                       title: L10n.Onboarding.title2,
                       description: L10n.Onboarding.description2),
        OnboardingStep(id: 2,
                       image: .onboardingProgress,
                       title: L10n.Onboarding.title3,
                       description: L10n.Onboarding.description3)
    ]
    
    func nextStepOnButton() {
        if currentStep < onboardingSteps.count - 1 {
            currentStep += 1
        } else {
            onboardingCondition = .autorizationView
        }
    }
    
    func skipButton() {
        currentStep = onboardingSteps.count - 1
    }
    
    func getNextButtonText() -> String {
        currentStep < onboardingSteps.count - 1 ? L10n.Onboarding.Button.next : L10n.Onboarding.Button.start
    }
}
