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
        Group {
            if let route = viewModel.route {
                switch route {
                case .onboarding:
                    OnboardingView()
                case .tabbar:
                    TabBarView()
                }
            } else {
                splashContent
            }
        }
    }

    private var splashContent: some View {
        ZStack {
            backgroundView

            VStack {
                Spacer()
                logoView
                Spacer()
                loadingView
            }
        }
        .onAppear {
            viewModel.start()
        }
    }

    private var backgroundView: some View {
        Image(.bgSplash)
            .resizable()
            .ignoresSafeArea()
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
                    .foregroundColor(.white)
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
                .foregroundColor(.white)
        }
        .padding(.bottom, 32)
    }
}

#Preview {
    SplashView()
}
