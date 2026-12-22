//
//  AppSymbol.swift
//  NutriLens
//
//  Created by Vladislav Sachok on 07.12.2026.
//

import SwiftUI

enum AppSymbol: String {
    //MARK: - Common
    case checkmarkCircleFill = "checkmark.circle.fill"
    case circle
    case envelope
    case lock
    case minus
    case plus
    
    //MARK: - Registration
    case chevronLeft = "chevron.left"
    case person
    
    //MARK: - NormResult
    case dropFill = "drop.fill"
    
    //MARK: - Questionnaire
    case infoCircleFill = "info.circle.fill"
    case calendar
    case ruler
    case scalemass
    
    //MARK: - UserProfile
    case figureStand = "figure.stand"
    case figureStandDress = "figure.stand.dress"
    case carFill = "car.fill"
    case figureWalk = "figure.walk"
    case boltFill = "bolt.fill"
    case chartLineDowntrendXyaxis = "chart.line.downtrend.xyaxis"
    case chartLineUptrendXyaxis = "chart.line.uptrend.xyaxis"
    case bicycle
    case equal
    
    //MARK: - CustomSectionTextFieldPassword
    case eyeSlash = "eye.slash"
    case eye
    
    //MARK: - TabBar
    case house
    case houseFill = "house.fill"
    case chartBar = "chart.bar"
    case chartBarFill = "chart.bar.fill"
    case personFill = "person.fill"
    
    //MARK: - Today
    case flameFill = "flame.fill"
    case forkKnife = "fork.knife"
}

extension Image {
    init(symbol: AppSymbol) {
        self.init(systemName: symbol.rawValue)
    }
}
