//
//  PasswordResetView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 21.11.2026.
//

import SwiftUI

struct PasswordResetView: View {
    var body: some View {
        ZStack {
            Color.bgPrimary.ignoresSafeArea()
            
            Text("Экран восстановления пароля (в разработке)")
                .font(.appMedium(of: 16))
                .foregroundStyle(.textSecondary)
        }
        .navigationTitle("Восстановление пароля")
        .navigationBarTitleDisplayMode(.inline)
    }
}
