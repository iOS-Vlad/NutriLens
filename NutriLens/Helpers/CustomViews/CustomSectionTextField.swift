//
//  CustomSectionTextField.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 17.11.2026.
//
//
import SwiftUI

struct CustomSectionTextField: View {
    
    @Binding var bindingValue: String
    var textSection: String
    var textFieldValue: String
    var leftIcon: String? = nil
    var borderColor: Color = Color(.brandPrimary)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(textSection)
                .foregroundStyle(Color(.textSecondary))
                .font(.appSemiBold(of: 13))
            
            HStack(spacing: 12) {
                if let leftIcon {
                    Image(systemName: leftIcon)
                        .font(.system(size: 18))
                        .foregroundStyle(Color(.textSecondary))
                }
                TextField(textFieldValue, text: $bindingValue)
                    .font(.appMedium(of: 16))
                    .foregroundStyle(Color(.textPrimary))
                    .textInputAutocapitalization(.never)
            }
            .padding(.horizontal, 16)
            .frame(height: 52)
            .background(
                Color(.bgSurface),
                in: RoundedRectangle(cornerRadius: 14)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(borderColor, lineWidth: 1.5)
            }
        }
    }
}
