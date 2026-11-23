//
//  Binding+Extension.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 23.11.2026.
//

import SwiftUI

extension Binding {
    func isNotNil<T>() -> Binding<Bool> where Value == T? {
        Binding<Bool>(
            get: { self.wrappedValue != nil },
            set: { if !$0 { self.wrappedValue = nil } }
        )
    }
}
