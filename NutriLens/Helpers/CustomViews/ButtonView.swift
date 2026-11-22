//
//  ButtonView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 14.11.2026.
//

import SwiftUI

struct ButtonView: View {
     
    let title: String
    let colorButton: Color
    let colorTitle: Color
    let fontStyle: SwiftUI.Font
    let action: () -> Void
    var iconButton: ImageResource? = nil
    var colorButtonIcon: Color? = nil
    var borderColor: Color? = nil
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 10) {
                if let iconButton {
                    Image(iconButton)
                        .resizable()
                        .renderingMode(colorButtonIcon != nil ? .template : .original)
                        .scaledToFit()
                        .frame(width: 22, height: 22)
                        .foregroundStyle(colorButtonIcon ?? .primary)
                }
                
                Text(title)
                    .font(fontStyle)
                    .foregroundStyle(colorTitle)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(colorButton, in: RoundedRectangle(cornerRadius: 16))
            .overlay {
                if let borderColor {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(borderColor, lineWidth: 1)
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        ButtonView(
            title: "Войти",
            colorButton: .brandPrimary,
            colorTitle: .white,
            fontStyle: .appBold(of: 16),
            action: { print("Login") }
        )
        
        ButtonView(
            title: "Продолжить с Google",
            colorButton: .white,
            colorTitle: .textPrimary,
            fontStyle: .appSemiBold(of: 16),
            action: { print("Google") },
            iconButton: .iconGoogle,
            borderColor: .gray.opacity(0.3)
        )

        ButtonView(
            title: "Продолжить с GitHub",
            colorButton: Color(red: 0.08, green: 0.11, blue: 0.10),
            colorTitle: .white,
            fontStyle: .appSemiBold(of: 16),
            action: { print("GitHub") },
            iconButton: .iconGithub,
            colorButtonIcon: .white
        )
    }
    .padding()
}

