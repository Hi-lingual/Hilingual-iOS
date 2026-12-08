//
//  WrapUpSnowRenderer.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/7/26.
//

import UIKit

enum WrapUpSnowRenderer {

    static func drawSnow(
        in context: CGContext,
        size: CGSize
    ) {
        let flakes: [(x: CGFloat, y: CGFloat, diameter: CGFloat, alpha: CGFloat)] = [
            (2, 1, 1.5, 0.35),
            (49.5, 15.5, 2, 0.5),
            (144, 41, 5, 1),
            (64, 61, 5, 1),
            (238, 12, 3, 0.8),
            (311, 29, 1.5, 0.35),
            (306, 57, 3, 0.8),
            (12, 74, 2, 0.5),
            (362, 74, 1.5, 0.35),
            (229, 85, 2, 0.5),
            (115.5, 102, 1.5, 0.35),
            (53, 130, 2, 0.5),
            (143, 147, 1.5, 0.35),
            (370, 159, 5, 1),
            (43, 193, 1.5, 0.35),
            (321, 203, 3, 0.8),
            (253, 221, 1.5, 0.35),
            (190, 249, 2, 0.5),
            (286.5, 576, 1.5, 0.35),
            (260, 588, 5, 1),
            (330, 604, 1.5, 0.35),
            (94.5, 632, 2, 0.5),
            (42, 649, 1.5, 0.35),
            (186.5, 661, 5, 1)
        ]

        let scaleX = size.width / 375
        let scaleY = size.height / 667

        for flake in flakes {
            let diameter = flake.diameter * scaleX

            context.setFillColor(
                UIColor.white.withAlphaComponent(flake.alpha).cgColor
            )

            context.fillEllipse(
                in: CGRect(
                    x: flake.x * scaleX - diameter / 2,
                    y: flake.y * scaleY - diameter / 2,
                    width: diameter,
                    height: diameter
                )
            )
        }
    }

    static func drawGradient(
        in context: CGContext,
        size: CGSize,
        colors: [UIColor]
    ) {
        guard let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors.map(\.cgColor) as CFArray,
            locations: [0, 1]
        ) else {
            return
        }

        context.drawLinearGradient(
            gradient,
            start: .zero,
            end: CGPoint(x: 0, y: size.height),
            options: []
        )
    }

    static func drawSolidBackground(
        in context: CGContext,
        size: CGSize,
        color: UIColor
    ) {
        context.setFillColor(color.cgColor)
        context.fill(CGRect(origin: .zero, size: size))
    }

    private static func random(_ seed: Int) -> CGFloat {
        let value = sin(Double(seed) * 12.9898) * 43758.5453
        return CGFloat(value - floor(value))
    }
}
