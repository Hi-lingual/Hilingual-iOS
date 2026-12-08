//
//  WrapUpVectorArt.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/9/26.
//

import UIKit

enum WrapUpSVGPath {

    static func make(_ data: String) -> CGPath {
        var tokens: [String] = []
        var number = ""

        func flush() {
            if !number.isEmpty {
                tokens.append(number)
                number = ""
            }
        }

        for character in data {
            if character.isLetter {
                flush()
                tokens.append(String(character))
            } else if character == "-" {
                flush()
                number = "-"
            } else if character == " " || character == "," {
                flush()
            } else {
                number.append(character)
            }
        }
        flush()

        let path = UIBezierPath()
        var index = 0
        var command = ""
        var current = CGPoint.zero
        var start = CGPoint.zero

        func value() -> CGFloat {
            defer { index += 1 }
            return CGFloat(Double(tokens[index]) ?? 0)
        }

        while index < tokens.count {
            if tokens[index].first?.isLetter == true {
                command = tokens[index]
                index += 1
            }

            switch command {
            case "M":
                let x = value()
                let y = value()
                current = CGPoint(x: x, y: y)
                start = current
                path.move(to: current)
                command = "L"

            case "L":
                let x = value()
                let y = value()
                current = CGPoint(x: x, y: y)
                path.addLine(to: current)

            case "H":
                let x = value()
                current = CGPoint(x: x, y: current.y)
                path.addLine(to: current)

            case "V":
                let y = value()
                current = CGPoint(x: current.x, y: y)
                path.addLine(to: current)

            case "C":
                let x1 = value()
                let y1 = value()
                let x2 = value()
                let y2 = value()
                let x = value()
                let y = value()
                current = CGPoint(x: x, y: y)
                path.addCurve(
                    to: current,
                    controlPoint1: CGPoint(x: x1, y: y1),
                    controlPoint2: CGPoint(x: x2, y: y2)
                )

            case "Z":
                path.close()
                current = start

            default:
                index += 1
            }
        }

        return path.cgPath
    }
}

final class WrapUpMailboxView: UIView {

    enum Variant {
        case open
        case sealed
    }

    private struct Part {
        let hex: UInt32
        let only: Variant?
        let d: String
    }

    private static let artSize = CGSize(width: 291, height: 415)

    private static let parts: [Part] = [
        Part(hex: 0xF35A28, only: nil, d: "M147 0.0205078C231.606 0.95438 290.791 32.9095 291 33.0225V63.6172H275.285V375.956H275.577C284.094 375.956 291 382.871 291 391.399V415H0V391.399C0.000263476 382.871 6.90372 375.956 15.4219 375.956H12.8047V63.6162H0V32.1475C51.5042 7.91491 100.947 -0.0957348 144 0.00292969V0H147V0.0205078ZM95.4482 342.159H144V342.158H95.4482V342.159Z"),
        Part(hex: 0xFF6937, only: nil, d: "M95.4486 293.792V342.159H145.152V375.956H12.8047V63.6165H145.152V293.792H95.4486Z"),
        Part(hex: 0xE34F1F, only: nil, d: "M291 391.399V415H145.153V375.956H275.577C284.094 375.956 291 382.87 291 391.399Z"),
        Part(hex: 0xE34F1F, only: nil, d: "M145.151 375.956V415H0V391.399C0 382.87 6.90341 375.956 15.4218 375.956H145.151Z"),
        Part(hex: 0xE34F1F, only: nil, d: "M47.145 82.2632H24.4473V363.137H47.145V82.2632Z"),
        Part(hex: 0xE34F1F, only: nil, d: "M265.39 82.2632H243.856V363.137H265.39V82.2632Z"),
        Part(hex: 0xD94313, only: nil, d: "M216.503 95.6658H72.75V139.37H216.503V95.6658Z"),
        Part(hex: 0x1A1A1A, only: .open, d: "M206.026 106.737H82.6436V127.133H206.026V106.737Z"),
        Part(hex: 0xE84F1C, only: nil, d: "M216.503 167.924H72.75V264.073H216.503V167.924Z"),
        Part(hex: 0xD94313, only: nil, d: "M275.285 63.6152V75.2699H236.872V375.957H229.888V75.2699H58.7821V375.957H52.9629V75.2699H12.8047V63.6152H275.285Z"),
        Part(hex: 0xFF6937, only: nil, d: "M145.151 0.00547309V63.6162H0V32.1476C51.9641 7.69869 101.829 -0.239512 145.151 0.00547309Z"),
        Part(hex: 0xF3F3F3, only: nil, d: "M194.966 293.792H145.149V342.158H194.966V293.792Z"),
        Part(hex: 0xFFFFFF, only: nil, d: "M145.151 293.792H95.4473V342.158H145.151V293.792Z"),
        Part(hex: 0xBDBDBD, only: nil, d: "M186.711 305.638C188.261 305.638 189.517 304.38 189.517 302.828C189.517 301.276 188.261 300.019 186.711 300.019C185.162 300.019 183.905 301.276 183.905 302.828C183.905 304.38 185.162 305.638 186.711 305.638Z"),
        Part(hex: 0xBDBDBD, only: nil, d: "M186.711 330.923C185.162 330.923 183.905 332.181 183.905 333.733C183.905 335.284 185.162 336.542 186.711 336.542C188.261 336.542 189.517 335.285 189.517 333.733C189.517 332.181 188.261 330.923 186.711 330.923Z"),
        Part(hex: 0xBDBDBD, only: nil, d: "M103.549 305.638C105.099 305.638 106.355 304.38 106.355 302.828C106.355 301.276 105.099 300.019 103.549 300.019C101.999 300.019 100.743 301.276 100.743 302.828C100.743 304.38 101.999 305.638 103.549 305.638Z"),
        Part(hex: 0xBDBDBD, only: nil, d: "M103.549 330.923C101.999 330.923 100.743 332.181 100.743 333.733C100.743 335.284 101.999 336.542 103.549 336.542C105.099 336.542 106.355 335.285 106.355 333.733C106.355 332.181 105.099 330.923 103.549 330.923Z"),
        Part(hex: 0xFFFFFF, only: nil, d: "M153.787 25.6064C154.812 25.6065 155.81 25.741 156.728 26.0107C157.645 26.2805 158.481 26.7128 159.264 27.2793L159.75 26.1465H164.525V41.5254C164.525 42.7126 164.31 43.8191 163.878 44.8174C163.419 45.7887 162.799 46.6524 162.017 47.3809C161.207 48.0824 160.289 48.622 159.21 49.0537C158.104 49.4314 156.917 49.6472 155.622 49.7012C154.462 49.7282 153.328 49.6201 152.249 49.4043C151.116 49.1615 150.117 48.7841 149.254 48.2715C148.337 47.7319 147.608 47.0303 147.041 46.167C146.447 45.3036 146.124 44.2509 146.043 43.0098H151.655C151.682 43.3334 151.79 43.657 152.006 43.9268C152.195 44.1695 152.465 44.3854 152.788 44.5742C153.085 44.7361 153.436 44.8443 153.813 44.9521C154.191 45.0331 154.569 45.0869 154.974 45.0869C155.459 45.0869 155.972 45.006 156.458 44.8711C156.917 44.7092 157.349 44.5208 157.727 44.251C158.077 43.9542 158.374 43.6033 158.59 43.2256C158.806 42.8209 158.913 42.3622 158.913 41.8496V40.2031C158.212 40.8777 157.429 41.3911 156.539 41.7148C155.622 42.0116 154.731 42.1465 153.813 42.1465C152.626 42.1195 151.52 41.9031 150.495 41.5254C149.443 41.0937 148.525 40.5277 147.77 39.8262C146.987 39.0977 146.394 38.2607 145.962 37.2354C145.503 36.2641 145.287 35.158 145.287 33.917C145.287 32.6758 145.504 31.5155 145.989 30.4902C146.421 29.465 147.041 28.6015 147.851 27.873C148.606 27.1716 149.524 26.6049 150.549 26.2002C151.574 25.8224 152.654 25.6064 153.787 25.6064ZM99.7842 36.7129C100.305 36.7129 100.753 37.0229 100.954 37.4688C101.411 37.2953 101.948 37.3938 102.316 37.7617C102.684 38.1301 102.782 38.666 102.608 39.123C103.054 39.3238 103.365 39.7722 103.365 40.293C103.365 40.814 103.054 41.2626 102.608 41.4629C102.782 41.9202 102.684 42.4572 102.316 42.8252C101.948 43.1936 101.411 43.2908 100.954 43.1172C100.753 43.563 100.305 43.874 99.7842 43.874C99.2639 43.8738 98.816 43.5626 98.6162 43.1172C98.1589 43.2909 97.6219 43.1932 97.2539 42.8252C96.8854 42.4566 96.7883 41.9202 96.9619 41.4629C96.5159 41.2621 96.2051 40.814 96.2051 40.293H96.2031C96.2033 39.7721 96.5141 39.3238 96.96 39.123C96.7866 38.666 96.8844 38.1296 97.252 37.7617C97.6204 37.3933 98.157 37.2953 98.6143 37.4688C98.8151 37.0229 99.2633 36.7129 99.7842 36.7129ZM173.916 34.4834C173.916 35.1577 173.997 35.7246 174.159 36.1562C174.321 36.6416 174.537 36.992 174.807 37.2617C175.076 37.5585 175.373 37.7475 175.751 37.8555C176.075 37.9903 176.425 38.0449 176.803 38.0449C177.612 38.0449 178.314 37.8016 178.907 37.2891C179.474 36.8034 179.852 36.156 180.041 35.3467V26.1455H185.653V42.1455H180.851L180.419 41.0127C179.771 41.5253 179.016 41.9301 178.206 42.2539C177.343 42.5237 176.56 42.6855 175.832 42.6855C174.753 42.6855 173.754 42.5233 172.837 42.2266C171.92 41.9028 171.109 41.4445 170.462 40.8779C169.76 40.2843 169.248 39.6096 168.87 38.8271C168.492 38.0447 168.304 37.1812 168.304 36.21V26.1455H173.916V34.4834ZM196.871 25.6064C197.896 25.6065 198.894 25.741 199.812 26.0107C200.729 26.2805 201.565 26.7128 202.348 27.2793L202.834 26.1465H207.609V42.1465H202.807L202.375 40.8516C201.62 41.472 200.756 41.9302 199.839 42.2539C198.868 42.5507 197.896 42.6855 196.897 42.6855C195.63 42.6585 194.469 42.4433 193.444 42.0117C192.392 41.58 191.502 40.9859 190.746 40.2305C189.991 39.475 189.397 38.5848 188.992 37.5596C188.56 36.5343 188.371 35.4277 188.371 34.1865C188.371 32.9454 188.587 31.7853 189.046 30.7061C189.478 29.6808 190.071 28.7633 190.854 28.0078C191.609 27.2523 192.499 26.6583 193.552 26.2266C194.577 25.8218 195.684 25.6064 196.871 25.6064ZM79.6123 29.6807L87.6797 27.4414V20.6426H93.292V42.1465H87.6797V32.082L79.6123 34.2949V42.1465H74V20.6426H79.6123V29.6807ZM112.076 42.1465H106.464V20.6426H112.076V42.1465ZM121.239 42.1465H115.666V29.6729H121.239V42.1465ZM135.046 25.6064C136.125 25.6064 137.124 25.7686 138.041 26.0654C138.958 26.3892 139.741 26.8475 140.442 27.4141C141.09 28.0077 141.63 28.6824 142.008 29.4648C142.385 30.2742 142.574 31.1377 142.574 32.082V42.1465H136.962V33.8086C136.962 33.1613 136.881 32.5949 136.719 32.1094C136.557 31.6777 136.341 31.2997 136.071 31.0029C135.802 30.7332 135.478 30.5441 135.154 30.4092C134.777 30.3013 134.426 30.2471 134.075 30.2471C133.266 30.2471 132.564 30.4899 131.997 30.9756C131.403 31.4882 130.999 32.1359 130.837 32.9453V42.1465H125.225V26.1465H130.027L130.459 27.2793C130.783 27.0365 131.134 26.794 131.512 26.5781C131.889 26.3893 132.267 26.2273 132.698 26.0654C133.076 25.9305 133.481 25.8218 133.913 25.7139C134.291 25.6599 134.668 25.6065 135.046 25.6064ZM216.998 42.1465H211.386V20.6426H216.998V42.1465ZM197.734 30.2744C196.601 30.2744 195.683 30.6247 195.009 31.3262C194.307 32.0547 193.983 32.9994 193.983 34.1865C193.983 35.3197 194.307 36.2643 195.009 36.9658C195.683 37.6943 196.601 38.0449 197.734 38.0449C198.867 38.0449 199.758 37.6941 200.459 36.9658C201.134 36.2643 201.484 35.3198 201.484 34.1865C201.484 32.9994 201.134 32.0547 200.459 31.3262C199.758 30.6249 198.867 30.2745 197.734 30.2744ZM154.65 30.2744C154.138 30.2744 153.652 30.3554 153.221 30.4902C152.762 30.6521 152.357 30.8679 152.033 31.1377C151.683 31.4614 151.412 31.8389 151.224 32.2705C151.008 32.7562 150.899 33.2964 150.899 33.917C150.899 34.5104 151.008 35.0498 151.224 35.4814C151.413 35.9401 151.682 36.3181 152.033 36.5879C152.357 36.9116 152.762 37.1278 153.221 37.2627C153.652 37.4245 154.138 37.5049 154.65 37.5049C155.136 37.5049 155.621 37.4245 156.08 37.2627C156.512 37.1278 156.917 36.9117 157.268 36.5879C157.591 36.3181 157.888 35.9401 158.104 35.4814C158.292 35.0498 158.4 34.5105 158.4 33.917C158.4 33.2964 158.292 32.7562 158.104 32.2705C157.888 31.839 157.591 31.4613 157.268 31.1377C156.917 30.8679 156.512 30.6521 156.08 30.4902C155.621 30.3554 155.136 30.2744 154.65 30.2744ZM102.63 33.2041H97.0566V20.7305H102.63V33.2041ZM118.381 20.4629C118.901 20.4629 119.35 20.7734 119.55 21.2188C120.007 21.0452 120.544 21.1437 120.912 21.5117C121.28 21.8801 121.377 22.416 121.204 22.873C121.65 23.0738 121.961 23.5221 121.961 24.043H121.962C121.962 24.564 121.651 25.0121 121.205 25.2129C121.379 25.6702 121.281 26.2071 120.913 26.5752C120.545 26.9437 120.008 27.0408 119.551 26.8672C119.35 27.3131 118.903 27.6239 118.382 27.624C117.861 27.624 117.413 27.3132 117.212 26.8672C116.755 27.0409 116.218 26.9432 115.85 26.5752C115.481 26.2066 115.384 25.6702 115.558 25.2129C115.112 25.0121 114.801 24.564 114.801 24.043C114.801 23.5222 115.111 23.0744 115.557 22.874C115.383 22.4168 115.481 21.8797 115.849 21.5117C116.217 21.1432 116.754 21.0462 117.211 21.2197C117.412 20.7737 117.86 20.4629 118.381 20.4629Z"),
    ]

    private static let keyholePath: CGPath = {
        let zoom: CGFloat = 1.767
        var transform = CGAffineTransform(translationX: -42, y: -244)
            .scaledBy(x: 1 / zoom, y: 1 / zoom)
            .translatedBy(x: 143.5004, y: 219.9228)
        let raw = SVGPathParser.make("M185.999 396.267C194.283 396.267 200.999 402.983 200.999 411.267C200.999 417.418 197.296 422.702 191.999 425.017V441.267H179.999V425.017C174.702 422.702 170.999 417.418 170.999 411.267C170.999 402.983 177.715 396.267 185.999 396.267Z")
        return raw.copy(using: &transform) ?? raw
    }()

    private let variant: Variant
    private var shapes: [(layer: CAShapeLayer, base: CGPath)] = []

    init(size: CGSize, variant: Variant = .open) {
        self.variant = variant
        super.init(frame: CGRect(origin: .zero, size: size))

        backgroundColor = .clear
        isUserInteractionEnabled = false

        for part in Self.parts where part.only == nil || part.only == variant {
            addShape(SVGPathParser.make(part.d), hex: part.hex)
        }

        if variant == .sealed {
            addShape(Self.keyholePath, hex: 0x212121)
        }

        layoutShapes()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layoutShapes()
    }

    private func addShape(_ path: CGPath, hex: UInt32) {
        let shape = CAShapeLayer()
        shape.fillColor = UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        ).cgColor
        shape.fillRule = .nonZero
        layer.addSublayer(shape)
        shapes.append((shape, path))
    }

    private func layoutShapes() {
        guard bounds.width > 0, bounds.height > 0 else { return }

        var transform = CGAffineTransform(
            scaleX: bounds.width / Self.artSize.width,
            y: bounds.height / Self.artSize.height
        )

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for item in shapes {
            item.layer.frame = bounds
            item.layer.path = item.base.copy(using: &transform)
        }
        CATransaction.commit()
    }
}

enum SVGPathParser {

    private enum Token {
        case command(Character)
        case number(CGFloat)
    }

    static func make(_ d: String) -> CGPath {
        let tokens = tokenize(d)
        let path = CGMutablePath()

        var index = 0
        var command: Character = "M"
        var current = CGPoint.zero
        var subpathStart = CGPoint.zero
        var lastCubic: CGPoint?
        var lastQuad: CGPoint?

        func number() -> CGFloat {
            guard index < tokens.count, case let .number(value) = tokens[index] else { return 0 }
            index += 1
            return value
        }

        func point(_ relative: Bool) -> CGPoint {
            let x = number()
            let y = number()
            return relative ? CGPoint(x: current.x + x, y: current.y + y) : CGPoint(x: x, y: y)
        }

        while index < tokens.count {
            if case let .command(next) = tokens[index] {
                command = next
                index += 1
            } else if command == "Z" || command == "z" {
                index += 1
                continue
            }

            let relative = command.isLowercase
            var cubic: CGPoint?
            var quad: CGPoint?

            switch Character(command.uppercased()) {
            case "M":
                let p = point(relative)
                path.move(to: p)
                current = p
                subpathStart = p
                command = relative ? "l" : "L"

            case "L":
                let p = point(relative)
                path.addLine(to: p)
                current = p

            case "H":
                let x = number()
                current.x = relative ? current.x + x : x
                path.addLine(to: current)

            case "V":
                let y = number()
                current.y = relative ? current.y + y : y
                path.addLine(to: current)

            case "C":
                let c1 = point(relative)
                let c2 = point(relative)
                let p = point(relative)
                path.addCurve(to: p, control1: c1, control2: c2)
                current = p
                cubic = c2

            case "S":
                let c1 = lastCubic.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                let c2 = point(relative)
                let p = point(relative)
                path.addCurve(to: p, control1: c1, control2: c2)
                current = p
                cubic = c2

            case "Q":
                let c = point(relative)
                let p = point(relative)
                path.addQuadCurve(to: p, control: c)
                current = p
                quad = c

            case "T":
                let c = lastQuad.map { CGPoint(x: 2 * current.x - $0.x, y: 2 * current.y - $0.y) } ?? current
                let p = point(relative)
                path.addQuadCurve(to: p, control: c)
                current = p
                quad = c

            case "Z":
                path.closeSubpath()
                current = subpathStart

            default:
                index += 1
            }

            lastCubic = cubic
            lastQuad = quad
        }

        return path
    }

    private static func tokenize(_ d: String) -> [Token] {
        var tokens: [Token] = []
        var buffer = ""

        func flush() {
            if let value = Double(buffer) {
                tokens.append(.number(CGFloat(value)))
            }
            buffer = ""
        }

        for ch in d {
            switch ch {
            case "e", "E":
                buffer.append(ch)
            case "-", "+":
                if let last = buffer.last, last == "e" || last == "E" {
                    buffer.append(ch)
                } else {
                    flush()
                    buffer.append(ch)
                }
            case ".":
                if buffer.contains(".") { flush() }
                buffer.append(ch)
            case "0"..."9":
                buffer.append(ch)
            default:
                flush()
                if ch.isLetter {
                    tokens.append(.command(ch))
                }
            }
        }

        flush()
        return tokens
    }
}

final class WrapUpEnvelopeView: UIView {

    static let designSize = CGSize(width: 180, height: 110)

    private static let flap = "M80.5395 65.8097C86.6208 69.6322 94.3544 69.6322 100.436 65.8097L180.963 15.1928C196.842 5.21139 189.77 -19.3271 171.014 -19.3271L9.96073 -19.3271C-8.79527 -19.3271 -15.8668 5.21138 0.0126839 15.1928L80.5395 65.8097Z"

    private static let mark = "M102.507 48.0823C103.042 48.0823 103.503 48.4022 103.71 48.8606C104.18 48.6821 104.732 48.783 105.11 49.1614C105.489 49.5403 105.59 50.0916 105.411 50.5618C105.87 50.7683 106.189 51.2293 106.189 51.7649C106.189 52.3005 105.869 52.7611 105.411 52.967C105.59 53.4372 105.49 53.989 105.111 54.3674C104.733 54.7463 104.181 54.8465 103.711 54.6682C103.504 55.1268 103.043 55.4465 102.508 55.4465C101.973 55.4465 101.511 55.1263 101.306 54.6682C100.835 54.8467 100.284 54.7468 99.9053 54.3684C99.5264 53.9895 99.4271 53.4382 99.6055 52.968C99.1469 52.7616 98.8272 52.3005 98.8271 51.7649H98.8252C98.8252 51.2292 99.145 50.7683 99.6035 50.5618C99.4251 50.0915 99.5259 49.5398 99.9043 49.1614C100.283 48.7825 100.834 48.682 101.305 48.8606C101.511 48.4023 101.971 48.0824 102.507 48.0823ZM81.7148 41.887L90.0049 39.5862V32.5989H95.7725V54.6965H90.0049V44.3547L81.7148 46.6282V54.6965H75.9473V32.5989H81.7148V41.887ZM105.367 45.5081H99.6406V32.6907H105.367V45.5081Z"

    init() {
        super.init(frame: CGRect(origin: .zero, size: Self.designSize))
        backgroundColor = UIColor(red: 72.0 / 255.0, green: 122.0 / 255.0, blue: 255.0 / 255.0, alpha: 1)
        isUserInteractionEnabled = false
        layer.cornerRadius = 8
        layer.masksToBounds = true

        let flapLayer = CAShapeLayer()
        flapLayer.path = WrapUpSVGPath.make(Self.flap)
        flapLayer.fillColor = UIColor.white.cgColor
        layer.addSublayer(flapLayer)

        let markLayer = CAShapeLayer()
        markLayer.path = WrapUpSVGPath.make(Self.mark)
        markLayer.fillColor = backgroundColor?.cgColor
        layer.addSublayer(markLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
