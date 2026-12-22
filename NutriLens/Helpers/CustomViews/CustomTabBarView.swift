//
//  CustomTabBarView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 15.12.2026.
//

import SwiftUI

struct CustomTabBarView: View {
    
    @Binding var selectedTab: AppTab
    let onAddTap: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                tabItemButton(for: tab)
            }
            addActionButton
                .padding(.leading, 8)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(
            Color(.bgSurface)
                .shadow(color: .black.opacity(0.05), radius: 12, x: 0, y: -4)
                .ignoresSafeArea(edges: .bottom)
        )
    }
    
    private func tabItemButton(for tab: AppTab) -> some View {
        let isSelected = selectedTab == tab
        
        return Button {
                selectedTab = tab
        } label: {
            VStack(spacing: 5) {
                Image(symbol: tab.icon(isSelected: isSelected))
                    .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color(.brandPrimary) : Color(.textTertiary))
                    .frame(height: 24)
                Text(tab.title)
                    .font(.appSemiBold(of: 11))
                    .foregroundStyle(isSelected ? Color(.brandPrimary) : Color(.textTertiary))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    private var addActionButton: some View {
        Button(action: onAddTap) {
            Image(symbol: .plus)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(
                    Color(.brandPrimary),
                    in: RoundedRectangle(cornerRadius: 18)
                )
                .shadow(color: Color(.brandPrimary).opacity(0.35), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
