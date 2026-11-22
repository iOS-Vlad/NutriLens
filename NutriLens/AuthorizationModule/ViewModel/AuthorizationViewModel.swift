//
//  AuthorizationViewModel.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 14.11.2026.
//

import SwiftUI
import Combine

final class AuthorizationViewModel: ObservableObject {
    
    @Published var isSecurePassword = false
    @Published var emailText: String = ""
    @Published var passwordText: String = ""


}
