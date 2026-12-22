//
//  SplashViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 13.11.2026.
//

import SwiftUI
import Combine

enum OnboardingCondition: String {
    case onboardingView
    case autorizationView
    case questionnaireView
    case tabbarView
}

final class SplashViewModel: ObservableObject {
    @AppStorage("onboardingCondition") var onboardingCondition: OnboardingCondition?
    
    @Published var spin: Double = 0
    @Published var isPresented = false

    func start() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            self.isPresented = true
        }

        withAnimation(.linear(duration: 0.8).repeatForever(autoreverses: false)) {
            spin = 360
        }
    }
}
