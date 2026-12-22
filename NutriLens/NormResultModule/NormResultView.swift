//
//  NormResultView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 03.12.2026.
//

import SwiftUI

struct NormResultView: View {
    
    let profile: UserProfile
    @State private var ringProgress: CGFloat = 0
    @AppStorage("onboardingCondition") private var onboardingCondition: OnboardingCondition = .questionnaireView
    
    var body: some View {
        ZStack {
            Color.bgPrimary
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                headerSection
                    .padding(.top, 16)
                calorieRingSection
                    .padding(.vertical, 8)
                macrosSection
                waterBannerSection
                Spacer()
                bottomActionSection
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, 16)
        }
    }
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text(L10n.Result.title)
                .font(.displayBold(of: 24))
                .foregroundStyle(.textPrimary)
                .tracking(-0.2)
            Text(L10n.Result.subtitle)
                .font(.appMedium(of: 16))
                .foregroundStyle(.textSecondary)
                .lineSpacing(2)
                .multilineTextAlignment(.center)
        }
    }
    
    private var calorieRingSection: some View {
        ZStack {
            Circle()
                .stroke(Color(.ringTrack), lineWidth: 16)
                .frame(width: 210, height: 210)
            
            Circle()
                .trim(from: 0, to: ringProgress)
                .stroke(
                    Color(.brandPrimary),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .frame(width: 210, height: 210)
                .rotationEffect(.degrees(-90))
            
            VStack(spacing: 4) {
                Text(formattedCalories)
                    .font(.displayBlack(of: 40))
                    .foregroundStyle(.textPrimary)
                    .monospacedDigit()
                Text(L10n.Result.Subtitle.colorie)
                    .font(.appSemiBold(of: 12))
                    .foregroundStyle(.textTertiary)
                    .tracking(0.2)
            }
        }
        .onAppear() {
            withAnimation(.easeOut(duration: 0.8).delay(0.15)) {
                ringProgress = 1.0
            }
        }
    }
    
    private var macrosSection: some View {
        HStack(spacing: 10) {
            macroCard(
                title: L10n.Result.proteins,
                grams: profile.proteinGrams,
                accentColor: .red
            )
            macroCard(
                title: L10n.Result.fats,
                grams: profile.fatGrams,
                accentColor: .yellow
            )
            macroCard(
                title: L10n.Result.carbohydrates,
                grams: profile.carbsGrams,
                accentColor: .blue
            )
        }
    }
    
    private func macroCard(title: String, grams: Int, accentColor: Color) -> some View {
        VStack(spacing: 8) {
            Circle()
                .fill(accentColor)
                .frame(width: 8, height: 8)
            Text(L10n.Result.Macros.grams(grams))
                .font(.displayBold(of: 20))
                .foregroundStyle(.textPrimary)
                .monospacedDigit()
            Text(title)
                .font(.appSemiBold(of: 12))
                .foregroundStyle(.textTertiary)
                .tracking(0.2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            Color(.bgSurface),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }
    
    private var waterBannerSection: some View {
        HStack(spacing: 12) {
            Image(symbol: .dropFill)
                .font(.system(size: 18))
                .foregroundStyle(.blue)
                .frame(width: 38, height: 38)
                .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(L10n.Result.Water.daily(formattedWater))
                    .font(.appBold(of: 15))
                    .foregroundStyle(.textPrimary)
                Text(L10n.Result.Water.glasses(profile.waterGlasses, glassWord(for: profile.waterGlasses)))
                    .font(.appMedium(of: 13))
                    .foregroundStyle(.textSecondary)
            }
            Spacer()
        }
        .padding(14)
        .background(
            Color(.bgSurface),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }
    
    private func glassWord(for count: Int) -> String {
        let remainder100 = count % 100
        let remainder10 = count % 10
        if remainder100 >= 11 && remainder100 <= 14 { return L10n.Result.Water.Glass.many }
        if remainder10 == 1 { return L10n.Result.Water.Glass.one }
        if remainder10 >= 2 && remainder10 <= 4 { return L10n.Result.Water.Glass.few }
        return L10n.Result.Water.Glass.many
    }
    
    private var bottomActionSection: some View {
        VStack(spacing: 12) {
            ButtonView(
                title: L10n.Result.Title.button,
                colorButton: .brandPrimary,
                colorTitle: .white,
                fontStyle: .appBold(of: 16),
                action: { onboardingCondition = .tabbarView }
            )
            Text(L10n.Result.Subtitle.button)
                .font(.appMedium(of: 12))
                .foregroundStyle(.textTertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .tracking(0.2)
        }
    }
    
    private var formattedCalories: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: profile.dailyCalories)) ?? "\(profile.dailyCalories)"
    }
    
    private var formattedWater: String {
        String(format: "%.1f", profile.waterLiters).replacingOccurrences(of: ".", with: ",")
    }
}

#Preview {
    NormResultView(
        profile: UserProfile.calculate(
            gender: .male,
            age: 24,
            heightCm: 178,
            currentWeightKg: 74,
            activityLevel: .light,
            goal: .lose,
            targetWeightKg: 68
        )
    )
}

