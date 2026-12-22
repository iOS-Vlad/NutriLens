//
//  QuestionnaireView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 24.11.2026.
//

import SwiftUI

struct QuestionnaireView: View {
    
    @StateObject private var viewModel = QuestionnaireViewModel()
    @AppStorage("onboardingCondition") private var onboardingCondition: OnboardingCondition = .questionnaireView
    
    var body: some View {
        applyNavigation(to: ZStack {
            Color.bgPrimary
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 24) {
                topNavigationBar
                    .padding(.top, 8)
                currentStepView
                    .transition(.opacity)
                Spacer()
                bottomActionButton
                    .padding(.bottom, 12)
            }
            .padding(.horizontal, 16)
            .animation(.easeInOut(duration: 0.25), value: viewModel.currentStep)
            
            if viewModel.isLoading {
                loadingOverlay
            }
        }
        )
    }
    
    @ViewBuilder
    private var currentStepView: some View {
        switch viewModel.currentStep {
        case 0:
            genderStepView
        case 1:
            bodyMetricsStepView
        case 2:
            activityStepView
        default:
            goalStepView
        }
    }
    
    @ViewBuilder
    private func applyNavigation<Content: View>(to content: Content) -> some View {
        content
            .alert(L10n.Questionnaire.alert, isPresented: $viewModel.errorMessage.isNotNil()) {
                Button(L10n.Authorization.Name.Button.alert, role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .fullScreenCover(item: $viewModel.calculatedProfile) { profile in
                NormResultView(profile: profile)
            }
    }
    
    private var topNavigationBar: some View {
        HStack(spacing: 14) {
            Button {
                if viewModel.currentStep > 0 {
                    viewModel.goBack()
                } else {
                    try? FirebaseManager.shared.signOut()
                    onboardingCondition = .autorizationView
                }
            } label: {
                Image(symbol: .chevronLeft)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 14))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    }
            }
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.18))
                        .frame(height: 6)
                    Capsule()
                        .fill(Color(.brandPrimary))
                        .frame(width: geometry.size.width * viewModel.progress, height: 6)
                        .animation(.easeInOut(duration: 0.3), value: viewModel.progress)
                }
            }
            .frame(height: 6)
            Text(viewModel.stepCounterText)
                .font(.appSemiBold(of: 14))
                .foregroundStyle(.textSecondary)
                .monospacedDigit()
        }
    }
    
    private var genderStepView: some View {
        VStack(alignment: .leading, spacing: 24) {
            
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.Questionnaire.Title.Your.gender)
                    .font(.displayBold(of: 30))
                    .foregroundStyle(.textPrimary)
                    .tracking(-0.3)
                Text(L10n.Questionnaire.Subtitle.Calorie.norm)
                    .font(.appMedium(of: 16))
                    .foregroundStyle(.textSecondary)
            }
            HStack(spacing: 12) {
                ForEach(Gender.allCases, id: \.self) { gender in
                    genderCard(for: gender)
                }
            }
        }
    }
    
    private func genderCard(for gender: Gender) -> some View {
        let isSelected = viewModel.selectedGender == gender
        
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.selectedGender = gender
            }
        } label: {
            VStack(spacing: 14) {
                Image(symbol: gender.iconName)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(isSelected ? Color(.brandPrimary) : Color(.textSecondary))
                Text(gender.title)
                    .font(.appBold(of: 17))
                    .foregroundStyle(.textPrimary)
                
                Image(symbol: isSelected ? .checkmarkCircleFill : .circle)
                    .font(.system(size: 20))
                    .foregroundStyle(isSelected ? Color(.brandPrimary) : Color.gray.opacity(0.3))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(
                isSelected ? Color(.brandPrimary).opacity(0.08) : Color(.bgSurface),
                in: RoundedRectangle(cornerRadius: 18)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isSelected ? Color(.brandPrimary) : Color.gray.opacity(0.2), lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(.plain)
    }
    
    private var bottomActionButton: some View {
        ButtonView(
            title: viewModel.nextButtonTitle,
            colorButton: viewModel.isCurrentStepValid ? .brandPrimary : .brandPrimary.opacity(0.5),
            colorTitle: .white,
            fontStyle: .appBold(of: 16),
            action: { viewModel.goNextOrComplete() }
        )
        .disabled(!viewModel.isCurrentStepValid)
    }
    
    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.25)
                .ignoresSafeArea()
            ProgressView()
                .tint(.white)
                .scaleEffect(1.3)
        }
    }
    
    private var bodyMetricsStepView: some View {
        VStack(alignment: .leading, spacing: 24) {
            
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.Questionnaire.Title.body)
                    .font(.displayBold(of: 30))
                    .foregroundStyle(.textPrimary)
                    .tracking(-0.3)
                Text(L10n.Questionnaire.Subtitle.body)
                    .font(.appMedium(of: 16))
                    .foregroundStyle(.textSecondary)
            }
            
            VStack(spacing: 12) {
                BodyMetricCard(
                    icon: .calendar,
                    title: L10n.Questionnaire.age,
                    value: viewModel.ageValue,
                    unit: viewModel.ageUnit,
                    isEmpty: viewModel.age == nil,
                    onDecrement: { viewModel.changeAge(by: -1) },
                    onIncrement: { viewModel.changeAge(by: 1) }
                )
                BodyMetricCard(
                    icon: .ruler,
                    title: L10n.Questionnaire.height,
                    value: viewModel.heightValue,
                    unit: viewModel.heightUnit,
                    isEmpty: viewModel.heightCm == nil,
                    onDecrement: { viewModel.changeHeight(by: -1) },
                    onIncrement: { viewModel.changeHeight(by: 1) }
                )
                BodyMetricCard(
                    icon: .scalemass,
                    title: L10n.Questionnaire.weight,
                    value: viewModel.currentWeightValue,
                    unit: viewModel.currentWeightUnit,
                    isEmpty: viewModel.currentWeightKg == nil,
                    onDecrement: { viewModel.changeCurrentWeight(by: -0.5) },
                    onIncrement: { viewModel.changeCurrentWeight(by: 0.5) }
                )
            }
        }
    }
    
    private var activityStepView: some View {
        VStack(alignment: .leading, spacing: 24) {
            
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.Questionnaire.Title.activity)
                    .font(.displayBold(of: 30))
                    .foregroundStyle(.textPrimary)
                    .tracking(-0.3)
                
                Text(L10n.Questionnaire.Subtitle.activity)
                    .font(.appMedium(of: 16))
                    .foregroundStyle(.textSecondary)
            }
            
            VStack(spacing: 10) {
                ForEach(ActivityLevel.allCases, id: \.self) { level in
                    activityCard(for: level)
                }
            }
        }
    }
    
    private func activityCard(for level: ActivityLevel) -> some View {
        let isSelected = viewModel.selectedActivity == level
        
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.selectedActivity = level
            }
        } label: {
            HStack(spacing: 14) {
                Image(symbol: level.iconName)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(isSelected ? Color(.brandPrimary) : Color(.textSecondary))
                    .frame(width: 44, height: 44)
                    .background(
                        isSelected ? Color(.brandPrimarySoft) : Color(.bgInput),
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.title)
                        .font(.appBold(of: 16))
                        .foregroundStyle(.textPrimary)
                    
                    Text(level.subtitle)
                        .font(.appMedium(of: 13))
                        .foregroundStyle(.textSecondary)
                        .lineLimit(1)
                }
                
                Spacer()
                
                Text(level.multiplierText)
                    .font(.appBold(of: 14))
                    .foregroundStyle(isSelected ? Color(.brandPrimary) : Color(.textTertiary))
            }
            .padding(14)
            .background(
                isSelected ? Color(.brandPrimary).opacity(0.08) : Color(.bgSurface),
                in: RoundedRectangle(cornerRadius: 18)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isSelected ? Color(.brandPrimary) : Color.gray.opacity(0.2), lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(.plain)
    }
    
    private var goalStepView: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.Questionnaire.Title.target)
                    .font(.displayBold(of: 30))
                    .foregroundStyle(.textPrimary)
                    .tracking(-0.3)
                Text(L10n.Questionnaire.Subtitle.target)
                    .font(.appMedium(of: 16))
                    .foregroundStyle(.textSecondary)
            }
            
            HStack(spacing: 10) {
                ForEach(FitnessGoal.allCases, id: \.self) { goal in
                    goalCard(for: goal)
                }
            }
            if viewModel.selectedGoal != .maintain {
                targetWeightCard
                    .transition(.opacity.combined(with: .move(edge: .top)))
                goalTimelineBanner
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.selectedGoal)
    }
    
    private func goalCard(for goal: FitnessGoal) -> some View {
        let isSelected = viewModel.selectedGoal == goal
        
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                viewModel.selectedGoal = goal
            }
        } label: {
            VStack(spacing: 12) {
                Image(symbol: goal.iconName)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(isSelected ? Color(.brandPrimary) : Color(.textSecondary))
                
                Text(goal.title)
                    .font(.appBold(of: 13))
                    .foregroundStyle(.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .padding(.horizontal, 6)
            .background(
                isSelected ? Color(.brandPrimary).opacity(0.08) : Color(.bgSurface),
                in: RoundedRectangle(cornerRadius: 18)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isSelected ? Color(.brandPrimary) : Color.gray.opacity(0.2), lineWidth: isSelected ? 1.5 : 1)
            }
        }
        .buttonStyle(.plain)
    }
    
    private var targetWeightCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.Questionnaire.Subtitle.weight)
                        .font(.appSemiBold(of: 11))
                        .foregroundStyle(.textTertiary)
                        .tracking(0.5)
                    Text(viewModel.targetWeightFormatted)
                        .font(.displayBold(of: 28))
                        .foregroundStyle(.textPrimary)
                        .monospacedDigit()
                }
                Spacer()
                Text(viewModel.weightDifferenceText)
                    .font(.appBold(of: 14))
                    .foregroundStyle(Color(.brandPrimary))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Color(.brandPrimarySoft),
                        in: Capsule()
                    )
            }
            
            Slider(
                value: $viewModel.targetWeightKg,
                in: viewModel.weightSliderRange,
                step: 0.5
            )
            .tint(Color(.brandPrimary))
        }
        .padding(16)
        .background(
            Color(.bgSurface),
            in: RoundedRectangle(cornerRadius: 20)
        )
    }
    
    private var goalTimelineBanner: some View {
        let paceText = viewModel.selectedGoal == .gain ? "+0,5" : "-0,5"
        let periodText = weeksFormatted(viewModel.estimatedWeeks)
        
        return HStack(alignment: .top, spacing: 10) {
            Image(symbol: .infoCircleFill)
                .font(.system(size: 16))
                .foregroundStyle(Color(.brandPrimary))
                .padding(.top, 2)
            
            Text(L10n.Questionnaire.Goal.timelineBanner(periodText, paceText))
                .font(.appMedium(of: 13))
                .foregroundStyle(.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(.bgSurface),
            in: RoundedRectangle(cornerRadius: 16)
        )
    }
    
    private func weeksFormatted(_ weeks: Int) -> String {
        let remainder100 = weeks % 100
        let remainder10 = weeks % 10
        let word: String
        
        if remainder100 >= 11 && remainder100 <= 14 {
            word = L10n.Questionnaire.Goal.Week.many
        } else if remainder10 == 1 {
            word = L10n.Questionnaire.Goal.Week.one
        } else if remainder10 >= 2 && remainder10 <= 4 {
            word = L10n.Questionnaire.Goal.Week.few
        } else {
            word = L10n.Questionnaire.Goal.Week.many
        }
        return "\(weeks) \(word)"
    }
}

#Preview {
    QuestionnaireView()
}
