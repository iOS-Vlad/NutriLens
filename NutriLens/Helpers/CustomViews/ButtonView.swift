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
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack {
                if let iconButton {
                    Image(iconButton)
                        .resizable()
                        .frame(width: 25, height: 25)
                        .foregroundColor(colorButtonIcon)
                }
                
                Text(title)
                    .foregroundColor(colorTitle)
                    .padding(.vertical, 16)
            }
            .frame(maxWidth: .infinity)
            .background(colorButton)
            .cornerRadius(16)
        }
    }
}

#Preview {
    ButtonView(
        title: "Next",
        colorButton: .brandPrimary,
        colorTitle: .white,
        fontStyle: .appBold(of: 16),
        action: { print("Next") },
        iconButton: .iconGithub,
        colorButtonIcon: .black
    )
}
