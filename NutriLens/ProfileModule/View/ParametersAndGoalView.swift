//
//  ParametersAndGoalView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.12.2026.
//

import SwiftUI

struct ParametersAndGoalView: View {
    
    @StateObject private var viewModel: ParametersAndGoalViewModel
    @Environment(\.dismiss) private var dismiss
    @AppStorage("onboardingCondition") private var onboardingCondition: OnboardingCondition = .tabbarView
    
    @State private var editingParameter: EditableParameterType?
    @State private var showRetakeSurveyAlert = false
    let onProfileUpdated: () -> Void
    
    init(initialProfile: UserProfile?, onProfileUpdated: @escaping () -> Void = {}) {
        _viewModel = StateObject(wrappedValue: ParametersAndGoalViewModel(initialProfile: initialProfile))
        self.onProfileUpdated = onProfileUpdated
    }
    
    var body: some View {
        ZStack {
            Color.bgPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                topBar
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        parametersCardSection
                        normSummaryCardSection
                        retakeSurveyButtonSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .sheet(item: $editingParameter) { param in
            parameterEditorSheet(for: param)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(.bgSurface).ignoresSafeArea())
                .presentationDetents([.height(320)])
                .presentationDragIndicator(.visible)
        }
        .alert("Пройти анкету заново?", isPresented: $showRetakeSurveyAlert) {
            Button("Пройти заново") {
                onboardingCondition = .onboardingView
            }
            Button("Отмена", role: .cancel) { }
        } message: {
            Text("Вы сможете заново указать свои параметры и рассчитать суточную норму. История дневника сохранится.")
        }
    }
    
    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.textPrimary)
                    .frame(width: 38, height: 38)
                    .background(Color(.bgSurface), in: Circle())
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Text("Параметры и цель")
                .font(.displayBold(of: 18))
                .foregroundStyle(.textPrimary)
            
            Spacer()
            
            Color.clear.frame(width: 38, height: 38)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
    
    private var parametersCardSection: some View {
        VStack(spacing: 0) {
            parameterRow(title: "Пол", value: viewModel.genderTitle) {
                editingParameter = .gender
            }
            Divider().padding(.leading, 16)
            
            parameterRow(title: "Возраст", value: viewModel.ageTitle) {
                editingParameter = .age
            }
            Divider().padding(.leading, 16)
            
            parameterRow(title: "Рост", value: viewModel.heightTitle) {
                editingParameter = .height
            }
            Divider().padding(.leading, 16)
            
            parameterRow(title: "Текущий вес", value: viewModel.currentWeightTitle) {
                editingParameter = .currentWeight
            }
            Divider().padding(.leading, 16)
            
            parameterRow(title: "Активность", value: viewModel.activityTitle) {
                editingParameter = .activity
            }
            Divider().padding(.leading, 16)
            
            parameterRow(title: "Цель", value: viewModel.goalTitle) {
                editingParameter = .goal
            }
            Divider().padding(.leading, 16)
            
            parameterRow(title: "Желаемый вес", value: viewModel.targetWeightTitle) {
                editingParameter = .targetWeight
            }
        }
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private func parameterRow(title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .font(.appMedium(of: 15))
                    .foregroundStyle(.textPrimary)
                
                Spacer()
                
                HStack(spacing: 6) {
                    Text(value)
                        .font(.appBold(of: 15))
                        .foregroundStyle(.textPrimary)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.textTertiary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 15)
        }
        .buttonStyle(.plain)
    }
    
    private var normSummaryCardSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ВАША НОРМА")
                .font(.appBold(of: 10))
                .foregroundStyle(.textTertiary)
                .tracking(0.6)
            
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(viewModel.dailyCaloriesText)
                    .font(.displayBold(of: 32))
                    .foregroundStyle(.textPrimary)
                    .monospacedDigit()
                Text("ккал")
                    .font(.appSemiBold(of: 15))
                    .foregroundStyle(.textSecondary)
            }
            
            HStack(spacing: 12) {
                Text("Б \(viewModel.proteinGrams) г")
                    .foregroundStyle(.pink)
                Text("Ж \(viewModel.fatGrams) г")
                    .foregroundStyle(.orange)
                Text("У \(viewModel.carbsGrams) г")
                    .foregroundStyle(.blue)
                Text("Вода \(viewModel.waterLitersText) л")
                    .foregroundStyle(.cyan)
            }
            .font(.appBold(of: 13))
            
            Text(viewModel.formulaExplanationText)
                .font(.appMedium(of: 12))
                .foregroundStyle(.textSecondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.brandPrimary).opacity(0.10), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private var retakeSurveyButtonSection: some View {
        Button {
            showRetakeSurveyAlert = true
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 15, weight: .semibold))
                Text("Пройти анкету заново")
                    .font(.appBold(of: 15))
            }
            .foregroundStyle(.textPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
    
    @ViewBuilder
    private func parameterEditorSheet(for param: EditableParameterType) -> some View {
        VStack(spacing: 16) {
            HStack {
                Text(param.title)
                    .font(.displayBold(of: 20))
                    .foregroundStyle(.textPrimary)
                Spacer()
                Button("Готово") {
                    let isWeight = (param == .currentWeight)
                    editingParameter = nil
                    Task {
                        await viewModel.recalculateAndSave(weightChanged: isWeight)
                        onProfileUpdated()
                    }
                }
                .font(.appBold(of: 15))
                .foregroundStyle(Color(.brandPrimary))
            }
            .padding(.top, 12)
            
            switch param {
            case .gender:
                Picker("Пол", selection: $viewModel.gender) {
                    ForEach(Gender.allCases, id: \.self) { g in
                        Text(g.title).tag(g)
                    }
                }
                .pickerStyle(.wheel)
            case .age:
                Picker("Возраст", selection: $viewModel.age) {
                    ForEach(14...100, id: \.self) { val in
                        Text("\(val) лет").tag(val)
                    }
                }
                .pickerStyle(.wheel)
            case .height:
                Picker("Рост", selection: $viewModel.heightCm) {
                    ForEach(120...230, id: \.self) { val in
                        Text("\(val) см").tag(val)
                    }
                }
                .pickerStyle(.wheel)
            case .currentWeight:
                let tenthsBinding = Binding<Int>(
                    get: { Int((viewModel.currentWeightKg * 10).rounded()) },
                    set: { viewModel.currentWeightKg = Double($0) / 10.0 }
                )
                Picker("Текущий вес", selection: tenthsBinding) {
                    ForEach(350...2200, id: \.self) { t in
                        Text("\(viewModel.formatWeight(Double(t) / 10.0)) кг").tag(t)
                    }
                }
                .pickerStyle(.wheel)
            case .activity:
                Picker("Активность", selection: $viewModel.activityLevel) {
                    ForEach(ActivityLevel.allCases, id: \.self) { level in
                        Text("\(level.title) \(level.multiplierText)").tag(level)
                    }
                }
                .pickerStyle(.wheel)
            case .goal:
                Picker("Цель", selection: $viewModel.goal) {
                    ForEach(FitnessGoal.allCases, id: \.self) { g in
                        Text(g.title).tag(g)
                    }
                }
                .pickerStyle(.wheel)
            case .targetWeight:
                let targetTenthsBinding = Binding<Int>(
                    get: { Int((viewModel.targetWeightKg * 10).rounded()) },
                    set: { viewModel.targetWeightKg = Double($0) / 10.0 }
                )
                Picker("Желаемый вес", selection: targetTenthsBinding) {
                    ForEach(350...2200, id: \.self) { t in
                        Text("\(viewModel.formatWeight(Double(t) / 10.0)) кг").tag(t)
                    }
                }
                .pickerStyle(.wheel)
            }
        }
        .padding(.horizontal, 20)
    }
}


