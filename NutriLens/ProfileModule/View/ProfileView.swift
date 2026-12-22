//
//  ProfileView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 22.12.2026.
//

import SwiftUI
import PhotosUI

struct ProfileView: View {
    
    @StateObject private var viewModel = ProfileViewModel()
    @AppStorage("onboardingCondition") private var onboardingCondition: OnboardingCondition = .tabbarView
    
    @State private var showCreateAccountSheet = false
    @State private var showSignOutAlert = false
    @State private var showParametersScreen = false
    @State private var selectedAvatarItem: PhotosPickerItem?
    
    let refreshTrigger: UUID
    
    init(refreshTrigger: UUID = UUID()) {
        self.refreshTrigger = refreshTrigger
    }
    
    var body: some View {
        ZStack {
            Color.bgPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    headerSection
                    userHeaderCard
                    if viewModel.isGuest {
                        guestWarningBanner
                    }
                    firstMenuCard
                    secondMenuCard
                    thirdMenuCard
                    accountActionsCard
                    footerDisclaimerSection
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 96)
            }
            .refreshable {
                await viewModel.loadProfileData()
            }
        }
        .task {
            await viewModel.loadProfileData()
        }
        .onChange(of: refreshTrigger) { _ in
            Task { await viewModel.loadProfileData() }
        }
        .onChange(of: selectedAvatarItem) { newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    viewModel.saveAvatar(image)
                }
            }
        }
        .alert("Выйти из аккаунта?", isPresented: $showSignOutAlert) {
            Button("Выйти", role: .destructive) {
                viewModel.signOut()
                onboardingCondition = .autorizationView
            }
            Button("Отмена", role: .cancel) { }
        } message: {
            Text(viewModel.isGuest
                 ? "Вы используете гостевой вход. При выходе данные этого профиля станут недоступны."
                 : "Вы сможете войти снова по своему email и паролю.")
        }
        .sheet(isPresented: $showCreateAccountSheet) {
            LinkAccountSheetView(diaryDaysCount: viewModel.diaryDaysCount) {
                Task { await viewModel.loadProfileData() }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.bgSurface).ignoresSafeArea())
            .presentationDetents([.height(500)])
            .presentationDragIndicator(.visible)
        }
        .navigationDestination(isPresented: $showParametersScreen) {
            ParametersAndGoalView(initialProfile: viewModel.userProfile) {
                Task { await viewModel.loadProfileData() }
            }
        }
    }
    
    private var headerSection: some View {
        Text("Профиль")
            .font(.displayBold(of: 30))
            .foregroundStyle(.textPrimary)
            .padding(.top, 8)
    }
    
    @ViewBuilder
    private var userHeaderCard: some View {
        if viewModel.isGuest {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color(.bgInput))
                        .frame(width: 54, height: 54)
                    
                    Image(systemName: "person")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(.textTertiary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Text(viewModel.userName)
                            .font(.displayBold(of: 18))
                            .foregroundStyle(.textPrimary)
                        
                        Text("ГОСТЬ")
                            .font(.appBold(of: 10))
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.orange.opacity(0.14), in: Capsule())
                    }
                    
                    Text(viewModel.userSubtitle)
                        .font(.appMedium(of: 13))
                        .foregroundStyle(.textSecondary)
                        .lineLimit(1)
                }
                
                Spacer()
            }
            .padding(16)
            .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
        } else {
            HStack(spacing: 16) {
                PhotosPicker(selection: $selectedAvatarItem, matching: .images) {
                    ZStack(alignment: .bottomTrailing) {
                        if let avatar = viewModel.avatarImage {
                            Image(uiImage: avatar)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 68, height: 68)
                                .clipShape(Circle())
                        } else {
                            Circle()
                                .fill(Color.orange)
                                .frame(width: 68, height: 68)
                                .overlay {
                                    Text(viewModel.avatarInitial)
                                        .font(.displayBold(of: 28))
                                        .foregroundStyle(.white)
                                }
                        }
                        
                        Image(systemName: "camera")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 24, height: 24)
                            .background(Color(.brandPrimary), in: Circle())
                            .overlay {
                                Circle().stroke(Color(.bgPrimary), lineWidth: 2)
                            }
                    }
                }
                .buttonStyle(.plain)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.userName)
                        .font(.displayBold(of: 20))
                        .foregroundStyle(.textPrimary)
                    
                    if !viewModel.userSubtitle.isEmpty {
                        Text(viewModel.userSubtitle)
                            .font(.appMedium(of: 13))
                            .foregroundStyle(.textSecondary)
                            .lineLimit(1)
                    }
                    
                    HStack(spacing: 8) {
                        if viewModel.hasGoogleLinked {
                            Image(.iconGoogle)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 15, height: 15)
                        }
                        if viewModel.hasGitHubLinked {
                            Image(.iconGithub)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 15, height: 15)
                        }
                        Text("· подтверждён")
                            .font(.appMedium(of: 12))
                            .foregroundStyle(.textTertiary)
                    }
                    .padding(.top, 2)
                }
                
                Spacer()
            }
            .padding(.vertical, 4)
        }
    }
    
    private var footerDisclaimerSection: some View {
        Text("NutriLens 1.0 · Не заменяет консультацию врача")
            .font(.appMedium(of: 12))
            .foregroundStyle(.textTertiary)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
    
    private var guestWarningBanner: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Не потеряйте свои данные")
                    .font(.displayBold(of: 18))
                    .foregroundStyle(.white)
                Text("Создайте аккаунт — дневник, вес и продукты перенесутся автоматически")
                    .font(.appMedium(of: 13))
                    .foregroundStyle(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Button {
                showCreateAccountSheet = true
            } label: {
                Text("Создать аккаунт")
                    .font(.appBold(of: 15))
                    .foregroundStyle(Color(.brandPrimary))
                    .frame(maxWidth: .infinity)
                    .frame(height: 46)
                    .background(.white, in: RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [Color(.brandPrimary), Color(.brandPrimary).opacity(0.85)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 22)
        )
    }
    
    private var firstMenuCard: some View {
        VStack(spacing: 0) {
            menuRow(
                icon: "target",
                iconColor: Color(.brandPrimary),
                title: "Мои параметры и цель",
                subtitle: viewModel.parametersSubtitle
            ) {
                showParametersScreen = true
            }
            
            Divider().padding(.leading, 62)
            
            menuRow(
                icon: "exclamationmark.circle",
                iconColor: .orange,
                title: "Аллергены и предпочтения",
                subtitle: viewModel.allergensSubtitle
            ) {
                // Подключить экран после создания
            }
        }
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private var secondMenuCard: some View {
        VStack(spacing: 0) {
            menuRow(
                icon: "star",
                iconColor: .orange,
                title: "Избранные продукты",
                subtitle: viewModel.favoritesSubtitle
            ) {
                // Подключить экран после создания
            }
            
            Divider().padding(.leading, 62)
            
            menuRow(
                icon: "plus.square",
                iconColor: .blue,
                title: "Мои продукты",
                subtitle: viewModel.customProductsSubtitle
            ) {
               // Подключить экран после создания
            }
            
            Divider().padding(.leading, 62)
            
            menuRow(
                icon: "fork.knife",
                iconColor: .purple,
                title: "Рецепты под остаток нормы",
                subtitle: viewModel.recipesSubtitle
            ) {
                // Подключить экран после создания
            }
        }
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private var thirdMenuCard: some View {
        VStack(spacing: 0) {
            menuRow(
                icon: "gearshape",
                iconColor: .textSecondary,
                title: "Настройки",
                subtitle: "Язык, тема, единицы"
            ) {
                // Подключить экран после создания
            }
            
            Divider().padding(.leading, 62)
            
            menuRow(
                icon: "square.and.arrow.up",
                iconColor: .textSecondary,
                title: "Экспорт дневника в CSV",
                subtitle: nil
            ) {
                // Подключить экран после создания
            }
        }
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private var accountActionsCard: some View {
        VStack(spacing: 0) {
            Button {
                showSignOutAlert = true
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.textSecondary)
                        .frame(width: 36, height: 36)
                        .background(Color(.bgInput), in: RoundedRectangle(cornerRadius: 11))
                    Text("Выйти")
                        .font(.appSemiBold(of: 15))
                        .foregroundStyle(.textPrimary)
                    
                    Spacer()
                }
                .padding(14)
            }
            .buttonStyle(.plain)
            
            Divider().padding(.leading, 62)
            
            Button {
                // Этап 10
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.stateError)
                        .frame(width: 36, height: 36)
                        .background(Color.stateError.opacity(0.10), in: RoundedRectangle(cornerRadius: 11))
                    Text("Удалить аккаунт")
                        .font(.appSemiBold(of: 15))
                        .foregroundStyle(.stateError)
                    
                    Spacer()
                }
                .padding(14)
            }
            .buttonStyle(.plain)
        }
        .background(Color(.bgSurface), in: RoundedRectangle(cornerRadius: 22))
    }
    
    private func menuRow(
        icon: String,
        iconColor: Color,
        title: String,
        subtitle: String?,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(iconColor)
                    .frame(width: 36, height: 36)
                    .background(iconColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.appSemiBold(of: 15))
                        .foregroundStyle(.textPrimary)
                    
                    if let subtitle {
                        Text(subtitle)
                            .font(.appMedium(of: 12))
                            .foregroundStyle(.textSecondary)
                            .lineLimit(1)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.textTertiary)
            }
            .padding(14)
        }
        .buttonStyle(.plain)
    }
}


