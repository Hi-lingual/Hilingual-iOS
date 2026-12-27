//
//  UIFont+.swift
//  HilingualPresentation
//
//  Created by 진소은 on 7/5/25.
//

import UIKit

extension UIFont {

    enum Family: String, CaseIterable {
        case Medium, Regular, SemiBold, Bold, ExtraBold
    }

    public static func registerFonts() {
        let fontNames = Family.allCases.map { "Pretendard-\($0.rawValue)" }
            + ["Anton-Regular", "Oswald-SemiBold"]

        for fontName in fontNames {
            guard let fontURL = Bundle.module.url(forResource: fontName, withExtension: "ttf") else {
    #if DEBUG
                print("\(fontName).ttf 파일을 찾을 수 없습니다.")
    #endif
                continue
            }

            var error: Unmanaged<CFError>?
            if !CTFontManagerRegisterFontsForURL(fontURL as CFURL, .process, &error) {
    #if DEBUG
                if let cfError = error?.takeRetainedValue() {
                    print("\(fontName).ttf 등록 실패: \(cfError)")
                } else {
                    print("\(fontName).ttf 등록 실패 (원인 미상)")
                }
    #endif
            } else {
    #if DEBUG
                print("\(fontName).ttf 등록 성공")
    #endif
            }
        }
    }

    static func pretendard(weight: Family = .Regular, size: CGFloat) -> UIFont {
        if let font = UIFont(name: "Pretendard-\(weight.rawValue)", size: size) {
            return font
        } else {
            print("Pretendard-\(weight.rawValue) loading failed, fallback to system font")
            return .systemFont(ofSize: size)
        }
    }

    static func anton(weight: Family = .Regular, size: CGFloat) -> UIFont {
        if let font = UIFont(name: "Anton-\(weight.rawValue)", size: size) {
            return font
        } else {
            print("Anton-\(weight.rawValue) loading failed, fallback to system font")
            return .systemFont(ofSize: size)
        }
    }

    static func oswald(weight: Family = .SemiBold, size: CGFloat) -> UIFont {
        if let font = UIFont(name: "Oswald-\(weight.rawValue)", size: size) {
            return font
        } else {
            print("Oswald-\(weight.rawValue) loading failed, fallback to system font")
            return .systemFont(ofSize: size)
        }
    }

    // MARK: - Pretendard

    enum PretendardStyle {
        case head_eb_90
        case head_b_36
        case head_b_26
        case head_sb_20
        case head_m_20
        case head_r_20
        case head_sb_18
        case head_m_18
        case head_r_18
        case head_sb_16

        case body_r_17
        case body_m_16
        case body_r_16
        case body_m_15
        case wrapup_body_m_15
        case body_r_15
        case body_sb_14
        case body_sb_16
        case body_m_14
        case body_r_14
        case body_m_12

        case cap_r_12
        case cap_r_10

        case display_ko_eb_28
    }

    static func pretendard(_ style: PretendardStyle) -> UIFont {
        switch style {
        case .head_eb_90: return .pretendard(weight: .ExtraBold, size: 90)
        case .head_b_36: return .pretendard(weight: .Bold, size: 36)
        case .head_b_26: return .pretendard(weight: .Bold, size: 26)
        case .head_sb_20: return .pretendard(weight: .SemiBold, size: 20)
        case .head_m_20: return .pretendard(weight: .Medium, size: 20)
        case .head_r_20: return .pretendard(weight: .Regular, size: 20)
        case .head_sb_18: return .pretendard(weight: .SemiBold, size: 18)
        case .head_m_18: return .pretendard(weight: .Medium, size: 18)
        case .head_r_18: return .pretendard(weight: .Regular, size: 18)
        case .head_sb_16: return .pretendard(weight: .SemiBold, size: 16)

        case .body_r_17: return .pretendard(weight: .Regular, size: 17)
        case .body_m_16: return .pretendard(weight: .Medium, size: 16)
        case .body_r_16: return .pretendard(weight: .Regular, size: 16)
        case .body_m_15: return .pretendard(weight: .Medium, size: 15)
        case .wrapup_body_m_15: return .pretendard(weight: .Medium, size: 15)
        case .body_r_15: return .pretendard(weight: .Regular, size: 15)
        case .body_sb_14: return .pretendard(weight: .SemiBold, size: 14)
        case .body_sb_16: return .pretendard(weight: .SemiBold, size: 16)
        case .body_m_14: return .pretendard(weight: .Medium, size: 14)
        case .body_r_14: return .pretendard(weight: .Regular, size: 14)
        case .body_m_12: return .pretendard(weight: .Medium, size: 12)

        case .cap_r_12: return .pretendard(weight: .Regular, size: 12)
        case .cap_r_10: return .pretendard(weight: .Regular, size: 10)

        case .display_ko_eb_28: return .pretendard(weight: .Bold, size: 28)
        }
    }

    // MARK: - Anton

    enum AntonStyle {
        case number_en_64

        case display_en_50
        case display_en_40
        case display_en_18
        case display_en_14
    }

    static func anton(_ style: AntonStyle) -> UIFont {
        switch style {
        case .number_en_64: return .anton(weight: .Regular, size: 64)

        case .display_en_50: return .anton(weight: .Regular, size: 50)
        case .display_en_40: return .anton(weight: .Regular, size: 40)
        case .display_en_18: return .anton(weight: .Regular, size: 18)
        case .display_en_14: return .anton(weight: .Regular, size: 14)
        }
    }

    // MARK: - Oswald

    enum OswaldStyle {
        case label_sb_13
    }

    static func oswald(_ style: OswaldStyle) -> UIFont {
        switch style {
        case .label_sb_13: return .oswald(weight: .SemiBold, size: 13)
        }
    }
}
