//
//  NSAttributedString+.swift
//  HilingualPresentation
//
//  Created by 진소은 on 8/11/25.
//

import UIKit

extension NSAttributedString {

    // MARK: - Pretendard

    static func pretendard(_ style: UIFont.PretendardStyle,
                           text: String,
                           lineBreakMode: NSLineBreakMode = .byTruncatingTail,
                           forceWrap: Bool = false) -> NSAttributedString {
        let font = UIFont.pretendard(style)

        let kernPercentage: CGFloat? = {
            switch style {
            case .head_sb_18: return 0.03

            case .body_m_15, .body_r_15: return 0.01
            case .wrapup_body_m_15: return 0

            case .display_ko_eb_28: return 0

            default: return nil
            }
        }()

        let lineHeightMultiple: CGFloat? = {
            switch style {
            case .body_m_16, .body_r_16,
                 .body_m_15, .body_r_15: return 1.4
            case .wrapup_body_m_15: return 1.5

            case .display_ko_eb_28: return 1.3

            default: return nil
            }
        }()

        return makeAttributedString(
            text: text,
            font: font,
            kernPercentage: kernPercentage,
            lineHeightMultiple: lineHeightMultiple,
            lineBreakMode: lineBreakMode,
            forceWrap: forceWrap
        )
    }

    // MARK: - Anton

    static func anton(_ style: UIFont.AntonStyle,
                      text: String,
                      lineBreakMode: NSLineBreakMode = .byTruncatingTail,
                      forceWrap: Bool = false) -> NSAttributedString {
        let font = UIFont.anton(style)

        let lineHeightMultiple: CGFloat? = {
            switch style {
            case .number_en_64: return 0.95

            case .display_en_50: return 1.02
            case .display_en_40: return 1.05
            case .display_en_18, .display_en_14: return nil
            }
        }()

        return makeAttributedString(
            text: text,
            font: font,
            kernPercentage: 0,
            lineHeightMultiple: lineHeightMultiple,
            lineBreakMode: lineBreakMode,
            forceWrap: forceWrap
        )
    }

    // MARK: - Oswald

    static func oswald(_ style: UIFont.OswaldStyle,
                       text: String,
                       lineBreakMode: NSLineBreakMode = .byTruncatingTail,
                       forceWrap: Bool = false) -> NSAttributedString {
        let font = UIFont.oswald(style)

        let lineHeightMultiple: CGFloat = {
            switch style {
            case .label_sb_13: return 1.2
            }
        }()

        return makeAttributedString(
            text: text,
            font: font,
            kernPercentage: 0,
            lineHeightMultiple: lineHeightMultiple,
            lineBreakMode: lineBreakMode,
            forceWrap: forceWrap
        )
    }

    // MARK: - Helper

    private static func makeAttributedString(
        text: String,
        font: UIFont,
        kernPercentage: CGFloat?,
        lineHeightMultiple: CGFloat?,
        lineBreakMode: NSLineBreakMode,
        forceWrap: Bool
    ) -> NSAttributedString {
        var attributes: [NSAttributedString.Key: Any] = [
            .font: font
        ]

        if let kernPercentage {
            attributes[.kern] = font.pointSize * kernPercentage
        }

        if let lineHeightMultiple {
            let lineHeight = font.pointSize * lineHeightMultiple

            let paragraph = NSMutableParagraphStyle()
            paragraph.minimumLineHeight = lineHeight
            paragraph.maximumLineHeight = lineHeight
            paragraph.lineBreakMode = lineBreakMode

            if forceWrap {
                paragraph.lineBreakStrategy = [.hangulWordPriority]
            }

            let baseline = (lineHeight - font.lineHeight) / 2

            attributes[.paragraphStyle] = paragraph
            attributes[.baselineOffset] = baseline
        }

        return NSAttributedString(
            string: text,
            attributes: attributes
        )
    }
}

extension NSMutableAttributedString {

    func applyPretendardFont(_ style: UIFont.PretendardStyle, range: NSRange) {
        addAttributes([.font: UIFont.pretendard(style)], range: range)
    }

    func applyAntonFont(_ style: UIFont.AntonStyle, range: NSRange) {
        addAttributes([.font: UIFont.anton(style)], range: range)
    }

    func applyOswaldFont(_ style: UIFont.OswaldStyle, range: NSRange) {
        addAttributes([.font: UIFont.oswald(style)], range: range)
    }
}
