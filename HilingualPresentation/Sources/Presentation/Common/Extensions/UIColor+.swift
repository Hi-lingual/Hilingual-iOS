//
//  UIColor+.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 7/5/25.
//

import UIKit

enum HilingualColor: String {
    
    case hilingualBlack = "HilingualBlack"
    case hilingualOrange = "HilingualOrange"
    case hilingualOrange50 = "HilingualOrange50"
    case hilingualBlue = "HilingualBlue"
    case hilingualBlue50 = "HilingualBlue50"
    
    case noun_bg = "Noun_bg"
    case pronoun_bg = "Pronoun_bg"
    case adj_bg = "Adj_bg"
    case adverb_bg = "Adverb_bg"
    case preposition_bg = "Preposition_bg"
    case interjection_bg = "Interjection_bg"
    case pronoun_text = "Pronoun_text"
    case adj_text = "Adj_text"
    case adverb_text = "Adverb_text"
    case preposition_text = "Preposition_text"
    
    case black = "Black"
    case gray850 = "Gray850"
    case gray700 = "Gray700"
    case gray500 = "Gray500"
    case gray400 = "Gray400"
    case gray300 = "Gray300"
    case gray200 = "Gray200"
    case gray100 = "Gray100"
    case white = "White"
    case dim = "dim"
    case dim2 = "dim2"
    
    case alertRed = "AlertREd"
    case infoBlue = "InfoBlue"

    case nightBase = "NightBase"
    case nightCard = "NightCard"
    case tagCard = "TagCard"
    case lamp = "Lamp"
    case mist = "Mist"
    case dusk = "Dusk"
    case nightSky0 = "NightSky0"
    case nightSky34 = "NightSky34"
    case nightSky72 = "NightSky72"
    case nightSky100 = "NightSky100"
    case nightCardGradientStart = "NightCardGradientStart"
    case nightCardGradientEnd = "NightCardGradientEnd"
    case earlyBirdStart = "EarlyBirdStart"
    case earlyBirdEnd = "EarlyBirdEnd"
    case daydreamerStart = "DaydreamerStart"
    case daydreamerEnd = "DaydreamerEnd"
    case goldenHourStart = "GoldenHourStart"
    case goldenHourEnd = "GoldenHourEnd"
}

extension UIColor {
    static func color(_ color: HilingualColor) -> UIColor {
        return UIColor(named: color.rawValue, in: .module, compatibleWith: nil) ?? .clear
    }
}

extension UIColor {
    static var hilingualBlack: UIColor { .color(.hilingualBlack) }
    static var hilingualOrange: UIColor { .color(.hilingualOrange) }
    static var hilingualOrange50: UIColor { .color(.hilingualOrange50) }
    static var hilingualBlue: UIColor { .color(.hilingualBlue) }
    static var hilingualBlue50: UIColor { .color(.hilingualBlue50) }
    
    static var noun_bg: UIColor { .color(.noun_bg) }
    static var pronoun_bg: UIColor { .color(.pronoun_bg) }
    static var adj_bg: UIColor { .color(.adj_bg) }
    static var adverb_bg: UIColor { .color(.adverb_bg) }
    static var preposition_bg: UIColor { .color(.preposition_bg) }
    static var interjection_bg: UIColor { .color(.interjection_bg) }
    static var pronoun_text: UIColor { .color(.pronoun_text) }
    static var adj_text: UIColor { .color(.adj_text) }
    static var adverb_text: UIColor { .color(.adverb_text) }
    static var preposition_text: UIColor { .color(.preposition_text) }
    
    static var black: UIColor { .color(.black) }
    static var gray850: UIColor { .color(.gray850) }
    static var gray700: UIColor { .color(.gray700) }
    static var gray500: UIColor { .color(.gray500) }
    static var gray400: UIColor { .color(.gray400) }
    static var gray300: UIColor { .color(.gray300) }
    static var gray200: UIColor { .color(.gray200) }
    static var gray100: UIColor { .color(.gray100) }
    static var white: UIColor { .color(.white) }
    static var dim: UIColor { .color(.dim) }
    static var dim2: UIColor { .color(.dim2) }
    
    static var alertRed: UIColor { .color(.alertRed) }
    static var infoBlue: UIColor { .color(.infoBlue) }

    static var nightBase: UIColor { .color(.nightBase) }
    static var nightCard: UIColor { .color(.nightCard) }
    static var tagCard: UIColor { .color(.tagCard) }
    static var lamp: UIColor { .color(.lamp) }
    static var mist: UIColor { .color(.mist) }
    static var dusk: UIColor { .color(.dusk) }
    static var nightSky0: UIColor { .color(.nightSky0) }
    static var nightSky34: UIColor { .color(.nightSky34) }
    static var nightSky72: UIColor { .color(.nightSky72) }
    static var nightSky100: UIColor { .color(.nightSky100) }
    static var nightCardGradientStart: UIColor { .color(.nightCardGradientStart) }
    static var nightCardGradientEnd: UIColor { .color(.nightCardGradientEnd) }
    static var earlyBirdStart: UIColor { .color(.earlyBirdStart) }
    static var earlyBirdEnd: UIColor { .color(.earlyBirdEnd) }
    static var daydreamerStart: UIColor { .color(.daydreamerStart) }
    static var daydreamerEnd: UIColor { .color(.daydreamerEnd) }
    static var goldenHourStart: UIColor { .color(.goldenHourStart) }
    static var goldenHourEnd: UIColor { .color(.goldenHourEnd) }
}

extension UIColor {
    convenience init(wrapUpHex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((wrapUpHex >> 16) & 0xFF) / 255,
            green: CGFloat((wrapUpHex >> 8) & 0xFF) / 255,
            blue: CGFloat(wrapUpHex & 0xFF) / 255,
            alpha: alpha
        )
    }
}
