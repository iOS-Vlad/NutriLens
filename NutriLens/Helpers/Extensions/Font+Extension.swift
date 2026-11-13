//
//  Font+Extension.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 13.11.2026.
//

import SwiftUI

extension SwiftUI.Font {
    
    // MARK: Manrope
    static func appRegular(of size: CGFloat) -> SwiftUI.Font {
        FontFamily.Manrope.regular.swiftUIFont(size: size)
    }

    static func appMedium(of size: CGFloat) -> SwiftUI.Font {
        FontFamily.Manrope.medium.swiftUIFont(size: size)
    }

    static func appSemiBold(of size: CGFloat) -> SwiftUI.Font {
        FontFamily.Manrope.semiBold.swiftUIFont(size: size)
    }

    static func appBold(of size: CGFloat) -> SwiftUI.Font {
        FontFamily.Manrope.bold.swiftUIFont(size: size)
    }

    static func appExtraBold(of size: CGFloat) -> SwiftUI.Font {
        FontFamily.Manrope.extraBold.swiftUIFont(size: size)
    }

    // MARK: Unbounded
    static func displayMedium(of size: CGFloat) -> SwiftUI.Font {
        FontFamily.Unbounded.medium.swiftUIFont(size: size)
    }

    static func displaySemiBold(of size: CGFloat) -> SwiftUI.Font {
        FontFamily.Unbounded.semiBold.swiftUIFont(size: size)
    }

    static func displayBold(of size: CGFloat) -> SwiftUI.Font {
        FontFamily.Unbounded.bold.swiftUIFont(size: size)
    }

    static func displayBlack(of size: CGFloat) -> SwiftUI.Font {
        FontFamily.Unbounded.black.swiftUIFont(size: size)
    }
}
