//
//  CustomSectionTextFieldPassword.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 18.11.2026.
//

import SwiftUI

struct CustomSectionTextFieldPassword: View {
    
    @Binding var bindingValue: String
    @Binding var secureValue: Bool
    var textSection: String
    var textFieldValue: String
    
    var secureTextField: some View {
        HStack(spacing: 12) {
            Group {
                if secureValue {
                    SecureField(textFieldValue, text: $bindingValue)
                } else {
                    TextField(textFieldValue, text: $bindingValue)
                }
            }
            .font(.appMedium(of: 16))
            .foregroundStyle(Color(.textPrimary))
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            
            Button {
                secureValue.toggle()
            } label: {
                Image(systemName: secureValue ? "eye.slash" : "eye")
                    .font(.system(size: 18))
                    .foregroundStyle(.gray)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(Color(.bgInput), in:
                        RoundedRectangle(cornerRadius: 14))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(textSection)
                .font(.appSemiBold(of: 13))
                .foregroundStyle(Color(.textSecondary))
            
            secureTextField
        }
    }
}
