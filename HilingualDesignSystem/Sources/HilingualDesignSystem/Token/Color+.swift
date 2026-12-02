//
//  Color+.swift
//  HilingualDesignSystem
//
//  Created by 성현주 on 12/2/26.
//

import SwiftUI

public extension Color {
    static var hilingualBlack: Color { Color("HilingualBlack", bundle: .module) }
    static var hilingualOrange: Color { Color("HilingualOrange", bundle: .module) }
    static var hilingualOrange50: Color { Color("HilingualOrange50", bundle: .module) }
    static var hilingualBlue: Color { Color("HilingualBlue", bundle: .module) }
    static var noun_bg: Color { Color("Noun_bg", bundle: .module) }
    static var pronoun_bg: Color { Color("Pronoun_bg", bundle: .module) }
    static var adj_bg: Color { Color("Adj_bg", bundle: .module) }
    static var adverb_bg: Color { Color("Adverb_bg", bundle: .module) }
    static var preposition_bg: Color { Color("Preposition_bg", bundle: .module) }
    static var interjection_bg: Color { Color("Interjection_bg", bundle: .module) }
    static var pronoun_text: Color { Color("Pronoun_text", bundle: .module) }
    static var adj_text: Color { Color("Adj_text", bundle: .module) }
    static var adverb_text: Color { Color("Adverb_text", bundle: .module) }
    static var preposition_text: Color { Color("Preposition_text", bundle: .module) }
    static var gray850: Color { Color("Gray850", bundle: .module) }
    static var gray700: Color { Color("Gray700", bundle: .module) }
    static var gray500: Color { Color("Gray500", bundle: .module) }
    static var gray400: Color { Color("Gray400", bundle: .module) }
    static var gray300: Color { Color("Gray300", bundle: .module) }
    static var gray200: Color { Color("Gray200", bundle: .module) }
    static var gray100: Color { Color("Gray100", bundle: .module) }
    static var dim: Color { Color("dim", bundle: .module) }
    static var dim2: Color { Color("dim2", bundle: .module) }
    static var alertRed: Color { Color("AlertREd", bundle: .module) }
    static var infoBlue: Color { Color("InfoBlue", bundle: .module) }
}

public extension ShapeStyle where Self == Color {
    static var hilingualBlack: Color { Color.hilingualBlack }
    static var hilingualOrange: Color { Color.hilingualOrange }
    static var hilingualOrange50: Color { Color.hilingualOrange50 }
    static var hilingualBlue: Color { Color.hilingualBlue }
    static var noun_bg: Color { Color.noun_bg }
    static var pronoun_bg: Color { Color.pronoun_bg }
    static var adj_bg: Color { Color.adj_bg }
    static var adverb_bg: Color { Color.adverb_bg }
    static var preposition_bg: Color { Color.preposition_bg }
    static var interjection_bg: Color { Color.interjection_bg }
    static var pronoun_text: Color { Color.pronoun_text }
    static var adj_text: Color { Color.adj_text }
    static var adverb_text: Color { Color.adverb_text }
    static var preposition_text: Color { Color.preposition_text }
    static var gray850: Color { Color.gray850 }
    static var gray700: Color { Color.gray700 }
    static var gray500: Color { Color.gray500 }
    static var gray400: Color { Color.gray400 }
    static var gray300: Color { Color.gray300 }
    static var gray200: Color { Color.gray200 }
    static var gray100: Color { Color.gray100 }
    static var dim: Color { Color.dim }
    static var dim2: Color { Color.dim2 }
    static var alertRed: Color { Color.alertRed }
    static var infoBlue: Color { Color.infoBlue }
}
