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
        for index in 0..<40 {
            let x = random(index * 3 + 7) * size.width
            let y = random(index * 3 + 8) * size.height
            let diameter = 1 + random(index * 3 + 9) * 1.8
            let alpha = 0.35 + random(index * 3 + 10) * 0.55

            context.setFillColor(
                UIColor.white.withAlphaComponent(alpha).cgColor
            )

            context.fillEllipse(
                in: CGRect(
                    x: x,
                    y: y,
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
