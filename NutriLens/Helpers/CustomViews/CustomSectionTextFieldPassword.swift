//
//  CustomSectionTextFieldPassword.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 18.11.2026.
//

import SwiftUI
import UIKit

struct CustomSectionTextFieldPassword: View {
    
    @Binding var bindingValue: String
    @Binding var secureValue: Bool
    var textSection: String
    var textFieldValue: String
    var leftIcon: String? = nil
    var borderColor: Color = .clear
    
    var secureTextField: some View {
        HStack(spacing: 12) {
            if let leftIcon {
                Image(systemName: leftIcon)
                    .font(.system(size: 18))
                    .foregroundStyle(Color(.textSecondary))
            }
            SecureTextFieldWrapper(
                text: $bindingValue,
                placeholder: textFieldValue,
                isSecure: secureValue
            )
            .frame(height: 24)
            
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
        .background(
            Color(.bgInput),
            in: RoundedRectangle(cornerRadius: 14)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(borderColor, lineWidth: 1.5)
        }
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

private struct SecureTextFieldWrapper: UIViewRepresentable {
    @Binding var text: String
    var placeholder: String
    var isSecure: Bool
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        textField.textColor = UIColor(named: "textPrimary") ?? .label
        textField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        textField.delegate = context.coordinator // Подключаем делегат
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        context.coordinator.parent = self
        
        if uiView.isSecureTextEntry != isSecure {
            let wasFirstResponder = uiView.isFirstResponder
            if wasFirstResponder { uiView.resignFirstResponder() }
            
            uiView.isSecureTextEntry = isSecure
            uiView.text = text
            
            if wasFirstResponder { uiView.becomeFirstResponder() }
        } else if uiView.text != text {
            uiView.text = text
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: SecureTextFieldWrapper
        
        init(_ parent: SecureTextFieldWrapper) {
            self.parent = parent
        }
        
        func textField(
            _ textField: UITextField,
            shouldChangeCharactersIn range: NSRange,
            replacementString string: String
        ) -> Bool {
            let currentText = parent.text
            if let textRange = Range(range, in: currentText) {
                let updatedText = currentText.replacingCharacters(in: textRange, with: string)
                parent.text = updatedText
                textField.text = updatedText
                
                if let newPosition = textField.position(from: textField.beginningOfDocument, offset: range.location + string.count) {
                    textField.selectedTextRange = textField.textRange(from: newPosition, to: newPosition)
                }
            }
            return false
        }
    }
}




