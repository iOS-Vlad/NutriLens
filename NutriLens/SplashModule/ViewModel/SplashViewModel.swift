//
//  SplashViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 13.11.2026.
//

import SwiftUI
import Combine

enum OnboardingCondition: String {
    case onboarding
    case tabbar
}

@MainActor
final class SplashViewModel: ObservableObject {
    @Published var spin: Double = 0
    @Published var route: OnboardingCondition?

    private var didStart = false

    func start() {
        guard !didStart else { return }
        didStart = true

        withAnimation(.linear(duration: 0.8).repeatForever(autoreverses: false)) {
            spin = 360
        }

        Task {
            try? await Task.sleep(for: .seconds(3))
            let raw = UserDefaults.standard.string(forKey: "onboardingCondition") ?? ""
            route = OnboardingCondition(rawValue: raw) ?? .onboarding
            UserDefaults.standard.set("tabbar", forKey: "onboardingCondition")
        }
    }
}
