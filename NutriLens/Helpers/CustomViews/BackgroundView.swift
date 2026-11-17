//
//  BackgroundView.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 14.11.2026.
//

import SwiftUI

struct BackgroundView: View {
    @State var image: ImageResource
    
    var body: some View {
        Image(image)
            .resizable()
            .ignoresSafeArea()
    }
}

#Preview {
    BackgroundView(image: .bgSplash)
}
