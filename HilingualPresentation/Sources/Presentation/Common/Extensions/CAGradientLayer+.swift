//
//  CAGradientLayer+.swift
//  HilingualPresentation
//

import UIKit

enum HilingualGradient {
    case nightSky
    case nightCardGradient
    case earlyBird
    case daydreamer
    case goldenHour
}

extension CAGradientLayer {
    static func gradient(_ style: HilingualGradient) -> CAGradientLayer {
        let layer = CAGradientLayer()
        layer.startPoint = CGPoint(x: 0.5, y: 0)
        layer.endPoint = CGPoint(x: 0.5, y: 1)

        switch style {
        case .nightSky:
            layer.colors = [UIColor.nightSky0.cgColor, UIColor.nightSky34.cgColor,
                            UIColor.nightSky72.cgColor, UIColor.nightSky100.cgColor]
            layer.locations = [0, 0.34, 0.72, 1]
        case .nightCardGradient:
            layer.colors = [UIColor.nightCardGradientStart.cgColor, UIColor.nightCardGradientEnd.cgColor]
            layer.locations = [0.0798, 1]
            layer.startPoint = CGPoint(x: 0.5, y: 1)
            layer.endPoint = CGPoint(x: 0.5, y: 0)
        case .earlyBird:
            layer.colors = [UIColor.earlyBirdStart.cgColor, UIColor.earlyBirdEnd.cgColor]
            layer.locations = [0, 1]
        case .daydreamer:
            layer.colors = [UIColor.daydreamerStart.cgColor, UIColor.daydreamerEnd.cgColor]
            layer.locations = [0, 1]
        case .goldenHour:
            layer.colors = [UIColor.goldenHourStart.cgColor, UIColor.goldenHourEnd.cgColor]
            layer.locations = [0, 1]
        }

        return layer
    }
}
