//
//  AuthorizationView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 14.11.2026.
//

import SwiftUI

struct AuthorizationView: View {
    
    @StateObject var viewModel = AuthorizationViewModel()
    
    var body: some View {
        ZStack {
            Color.bgPrimary.ignoresSafeArea()
            
            VStack {
                header
                Spacer()
                formRegistration
            }
        }
    }
    
    var header: some View {
        VStack(alignment: .leading) {
            Image(.logoMark)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: 70, maxHeight: 70)
            Text(L10n.Authorization.Title.login)
                .font(.displayBold(of: 30))
                .foregroundStyle(.textPrimary)
            Text(L10n.Authorization.subtitle)
                .font(.appMedium(of: 16))
                .foregroundStyle(.textSecondary)
        }
    }
    
    var formRegistration: some View {
        VStack(alignment: .leading) {
            Text(L10n.Authorization.Email.textfield)
                .foregroundStyle(.textSecondary)
                .font(.appSemiBold(of: 13))
            TextField(L10n.Authorization.Email.textfield, text: $name)
                .font(.appMedium(of: 16))
                .foregroundStyle(Color(.textPrimary))
                .background(Color(.bgSurface), in:
                    RoundedRectangle(cornerRadius: 14))
                .overlay {
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color(.brandPrimary), lineWidth: 1.5)
                }
        }
    }
}

#Preview {
    AuthorizationView()
}
