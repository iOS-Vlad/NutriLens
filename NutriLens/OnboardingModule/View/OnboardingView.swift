//
//  OnboardingView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 13.11.2026.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    
    var body: some View {
        ZStack {
            BackgroundView(image: .bgSoft)
            
            VStack {
                skipButton
                Spacer()
                onboardingPreview
                Spacer()
                pageControl
                ButtonView(
                    title: viewModel.getNextButtonText(),
                    colorButton: .brandPrimary,
                    colorTitle: .textOnPrimary,
                    fontStyle: .appBold(of: 16),
                    action: {
                        viewModel.nextStepOnButton()
                    },
                )
                .padding([.horizontal, .vertical], 16)
            }
        }
    }
    
    
    var skipButton: some View {
        HStack {
            Spacer()
            
            Button {
                viewModel.skipButton()
            } label: {
                Text(L10n.Onboarding.Button.skip)
                    .foregroundColor(.brandPrimary)
                    .font(.appBold(of: 15))
            }
        }
        .padding([.top, .trailing], 16)
    }
    
    var onboardingPreview: some View {
        VStack {
            TabView(selection: $viewModel.currentStep) {
                ForEach(viewModel.onboardingSteps, id: \.id) { item in
                    VStack {
                        Image(item.image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 300, maxHeight: 300)
                        
                        VStack(alignment: .leading, spacing: 16) {
                            Text(item.title)
                                .multilineTextAlignment(.leading)
                                .font(.displayBold(of: 30))
                                .foregroundColor(.textPrimary)
                                .tracking(-0.3)
                                .padding(.horizontal, 16)
                            
                            Text(item.description)
                                .multilineTextAlignment(.leading)
                                .font(.appMedium(of: 16))
                                .foregroundColor(.textSecondary)
                                .lineSpacing(2)
                                .padding(.horizontal, 16)
                        }
                    }
                    .tag(item)
                    .padding(.top, 16)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        }
    }
    
    var pageControl: some View {
        HStack {
            ForEach(viewModel.onboardingSteps, id: \.id) { item in
                if item.id == viewModel.currentStep {
                    Rectangle()
                        .frame(width: 30, height: 10)
                        .cornerRadius(10)
                        .foregroundColor(.brandPrimary)
                } else {
                    Circle()
                        .frame(width: 10, height: 10)
                        .foregroundColor(.textTertiary)
                }
            }
            Spacer()
        }
        .padding(.leading, 16)
    }
}



#Preview {
    OnboardingView()
}
