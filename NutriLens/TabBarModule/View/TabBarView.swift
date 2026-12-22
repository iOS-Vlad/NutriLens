//
//  TabBarView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 13.11.2026.
//

import SwiftUI

enum AppTab: Int, CaseIterable {
    case today
    case progress
    case profile
    
    var title: String {
        switch self {
        case .today: return "Сегодня"
        case .progress: return "Прогресс"
        case .profile: return "Профиль"
        }
    }
    
    func icon(isSelected: Bool) -> AppSymbol {
        switch self {
        case .today: return isSelected ? .houseFill : .house
        case .progress: return isSelected ? .chartBarFill : .chartBar
        case .profile: return isSelected ? .personFill : .person
        }
    }
}

struct TabBarView: View {
    
    @State private var selectedTab: AppTab = .today
    @State private var showAddMealSheet: Bool = false
    @State private var todayRefreshTrigger = UUID()
    
    var body: some View {
        ZStack {
            NavigationStack {
                TodayView(
                    refreshTrigger: todayRefreshTrigger,
                    onAddProductTap: { showAddMealSheet = true }
                )
            }
            .opacity(selectedTab == .today ? 1 : 0)
            .allowsHitTesting(selectedTab == .today)
            
            NavigationStack {
                ProgressStatsView(refreshTrigger: todayRefreshTrigger)
            }
            .opacity(selectedTab == .progress ? 1 : 0)
            .allowsHitTesting(selectedTab == .progress)
            
            NavigationStack {
                ProfileView(refreshTrigger: todayRefreshTrigger)
            }
            .opacity(selectedTab == .profile ? 1 : 0)
            .allowsHitTesting(selectedTab == .profile)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CustomTabBarView(
                selectedTab: $selectedTab,
                onAddTap: { showAddMealSheet = true }
            )
        }
        .fullScreenCover(isPresented: $showAddMealSheet) {
            AddMealView(onMealAdded: {
                todayRefreshTrigger = UUID()
            })
        }
    }
}

#Preview {
    TabBarView()
}



