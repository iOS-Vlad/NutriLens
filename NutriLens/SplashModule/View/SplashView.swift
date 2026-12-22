//
//  SplashView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 13.11.2026.
//

import SwiftUI

struct SplashView: View {
    @StateObject private var viewModel = SplashViewModel()

    var body: some View {
        ZStack {
            BackgroundView(image: .bgSplash)

            VStack {
                Spacer()
                logoView
                Spacer()
                loadingView
            }
        }
        .fullScreenCover(isPresented: $viewModel.isPresented) {
            switch viewModel.onboardingCondition {
            case .onboardingView:
                OnboardingView()
            case .autorizationView:
                AuthorizationView()
            case .questionnaireView:
                QuestionnaireView()
            case .tabbarView:
                TabBarView()
            case .none:
                OnboardingView()
            }
        }
        .task {
            viewModel.start()
        }
    }
    
    private var logoView: some View {
        VStack(alignment: .center) {
            Image(.logoMarkWhite)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 150, maxHeight: 150)

            VStack(alignment: .center, spacing: 5) {
                Text(L10n.Splash.title)
                    .font(.displayBold(of: 34))
                    .foregroundColor(.white)

                Text(L10n.Splash.subtitle)
                    .font(.appSemiBold(of: 16))
                    .foregroundStyle(Color.white.opacity(0.85))
            }
            .padding(.top, 10)
        }
    }

    private var loadingView: some View {
        VStack(spacing: 12) {
            Circle()
                .trim(from: 0.12, to: 0.88)
                .stroke(.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: 40, height: 40)
                .rotationEffect(.degrees(viewModel.spin))

            Text(L10n.Splash.Loading.checkingSession)
                .font(.appSemiBold(of: 13))
                .foregroundColor(Color.white.opacity(0.8))
        }
        .padding(.bottom, 32)
    }
}

#Preview {
    SplashView()
}
