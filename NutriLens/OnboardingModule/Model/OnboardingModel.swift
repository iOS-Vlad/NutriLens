//
//  OnboardingModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 14.11.2026.
//

import Foundation

struct OnboardingStep: Hashable {
    let id: Int
    let image: ImageResource
    let title: String
    let description: String
}
