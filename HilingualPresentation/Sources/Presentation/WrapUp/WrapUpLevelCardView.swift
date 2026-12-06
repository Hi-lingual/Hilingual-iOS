//
//  WrapUpLevelCardView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/2/26.
//

import Photos
import UIKit
import SnapKit

final class WrapUpLevelCardView: BaseUIView {

    // MARK: - Type
    
    struct Content {
        enum Background {
            case solid(UIColor)
            case gradient(start: UIColor, end: UIColor)
        }

        let you: String
        let title: String
        let subtitle: String
        let message: String
        let hashtag: String
        let illustration: UIImage?

        let questionMark: UIImage?
        let background: Background
        let tagColor: UIColor

        init(level: WrapUpLevel, nickname: String) {
            you = "You are..."
            title = level.title
            subtitle = level.subtitle
            message = level.message(nickname: nickname)
            hashtag = "#Hilingual"
            illustration = level.illustration
            questionMark = nil
            background = level.background
            tagColor = .tagCard
        }
    }

    var onFinish: (() -> Void)?
    
    // MARK: - Properties

    private let content: Content
    private let cardTopInset: CGFloat
    
    // MARK: - UI Components

    private let cardView = UIView()
    private let gradientLayer = CAGradientLayer()
    private let youLabel = UILabel()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let dashedLine = DashedLineView()
    private let messageLabel = UILabel()
    private let tagView = UIView()
    private let tagLabel = UILabel()

    private let glowView = RadialGlowView()
    private let raysContainer = UIView()
    private var rays: [UIView] = []
    private let illustrationView = UIView()
    private let floatView = UIView()
    private let bodyImageView = UIImageView()
    private let questionImageView = UIImageView()

    init(content: Content, cardTopInset: CGFloat = 142) {
        self.content = content
        self.cardTopInset = cardTopInset
        super.init(frame: .zero)
        alpha = 0
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = cardView.bounds
    }

    func play() {
        guard !UIAccessibility.isReduceMotionEnabled else {
            showFinalState()
            return
        }

        alpha = 1
        layoutIfNeeded()
        resetAnimations()

        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self] in self?.onFinish?() }
        playIllustration()
        playGlowAndRays()
        playTexts()
        playQuestionMark()
        CATransaction.commit()

        playReveal()
        startFloat(delay: 2.2)
    }

    func showFinalState(floating: Bool = true) {
        alpha = 1
        resetAnimations()
        if floating { startFloat(delay: 0) }
    }
    
    // MARK: - Setup Methods

    override func setUI() {
        clipsToBounds = false

        switch content.background {
        case .solid(let color):
            cardView.backgroundColor = color
        case .gradient(let start, let end):
            gradientLayer.colors = [start.cgColor, end.cgColor]
            gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
            gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
            cardView.layer.insertSublayer(gradientLayer, at: 0)
        }
        cardView.layer.cornerRadius = 16
        cardView.clipsToBounds = true

        youLabel.attributedText = styled(
            content.you,
            font: .oswald(.label_sb_13),
            color: .white,
            lineHeight: 15.6
        )

        titleLabel.attributedText = styled(
            content.title,
            font: .anton(.display_en_40),
            color: .white,
            lineHeight: 50
        )

        subtitleLabel.attributedText = styled(
            content.subtitle,
            font: .pretendard(.wrapup_body_m_15),
            color: .white,
            lineHeight: 22.5
        )

        messageLabel.attributedText = styled(
            content.message,
            font: .pretendard(.wrapup_body_m_15),
            color: .white,
            lineHeight: 22.5
        )

        [youLabel, titleLabel, subtitleLabel, messageLabel].forEach {
            $0.textAlignment = .center
            $0.numberOfLines = 0
            $0.lineBreakStrategy = .hangulWordPriority
        }

        tagView.backgroundColor = content.tagColor

        tagLabel.attributedText = styled(
            content.hashtag,
            font: .pretendard(.cap_r_12),
            color: UIColor(wrapUpHex: 0xC9D4FF),
            lineHeight: 18
        )

        bodyImageView.image = content.illustration
        bodyImageView.contentMode = .scaleAspectFit
        questionImageView.image = content.questionMark
        questionImageView.contentMode = .scaleAspectFit

        questionImageView.layer.anchorPoint = CGPoint(x: 0.5, y: 1)

        [glowView, raysContainer, illustrationView].forEach { $0.isUserInteractionEnabled = false }

        let colors: [UIColor] = [
            .white, UIColor(wrapUpHex: 0xFF6937), UIColor(wrapUpHex: 0xC9D4FF),
            .white, UIColor(wrapUpHex: 0xFF6937), UIColor(wrapUpHex: 0xC9D4FF),
            .white, UIColor(wrapUpHex: 0xFF6937)
        ]
        rays = colors.map { color in
            let ray = UIView()
            ray.backgroundColor = color
            ray.layer.cornerRadius = 3
            ray.layer.opacity = 0
            return ray
        }
        
        addSubviews(cardView, glowView, raysContainer, illustrationView)
        cardView.addSubviews(youLabel, titleLabel, subtitleLabel, dashedLine, messageLabel, tagView)
        tagView.addSubview(tagLabel)
        illustrationView.addSubview(floatView)
        floatView.addSubviews(bodyImageView, questionImageView)
        rays.forEach { raysContainer.addSubview($0) }
    }

    override func setLayout() {
        cardView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(cardTopInset)
            $0.horizontalEdges.equalToSuperview().inset(16)
            $0.height.equalTo(cardView.snp.width).multipliedBy(526.0 / 343.0)
        }

        youLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(40)
            $0.centerX.equalToSuperview()
        }
        
        titleLabel.snp.makeConstraints {
            $0.top.equalTo(youLabel.snp.bottom).offset(8)
            $0.centerX.equalToSuperview()
            $0.height.greaterThanOrEqualTo(50)
        }
        
        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(12)
            $0.centerX.equalToSuperview()
        }
        
        dashedLine.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(20)
            $0.bottom.equalToSuperview().inset(121)
            $0.height.equalTo(1)
        }
        
        messageLabel.snp.makeConstraints {
            $0.bottom.equalToSuperview().inset(82)
            $0.centerX.equalToSuperview()
        }
        
        tagView.snp.makeConstraints {
            $0.leading.trailing.bottom.equalToSuperview()
            $0.height.equalTo(42)
        }
        
        tagLabel.snp.makeConstraints { $0.center.equalToSuperview() }

        illustrationView.snp.makeConstraints {
            $0.horizontalEdges.equalTo(cardView).inset(20)
            $0.top.equalTo(cardView).offset(141)
            $0.height.equalTo(illustrationView.snp.width).multipliedBy(264.0 / 303.0)
        }
        
        floatView.snp.makeConstraints { $0.edges.equalToSuperview() }
        bodyImageView.snp.makeConstraints { $0.edges.equalToSuperview() }

        questionImageView.snp.makeConstraints {
            $0.width.equalTo(floatView).multipliedBy(13.865 / 303.0)
            $0.height.equalTo(floatView).multipliedBy(26.3189 / 264.0)
            $0.centerX.equalTo(floatView.snp.trailing).multipliedBy((216.23 + 13.865 / 2) / 303.0)
            $0.centerY.equalTo(floatView.snp.bottom).multipliedBy((26.64 + 26.3189 / 2) / 264.0)
        }

        glowView.snp.makeConstraints {
            $0.center.equalTo(illustrationView)
            $0.size.equalTo(260)
        }
        
        raysContainer.snp.makeConstraints {
            $0.center.equalTo(illustrationView)
            $0.size.equalTo(1)
        }
        
        rays.forEach { ray in
            ray.snp.makeConstraints {
                $0.center.equalToSuperview()
                $0.size.equalTo(CGSize(width: 6, height: 22))
            }
        }
    }
    
    // MARK: - Animation

    private func playIllustration() {
        let keyTimes: [NSNumber] = [0, 0.2, 0.28, 0.35, 0.44, 0.52, 0.6, 0.86, 1]
        let timings: [CAMediaTimingFunction] = [
            Curve.illPop,
            CAMediaTimingFunction(name: .easeInEaseOut),
            CAMediaTimingFunction(name: .easeInEaseOut),
            CAMediaTimingFunction(name: .linear),
            CAMediaTimingFunction(name: .linear),
            CAMediaTimingFunction(name: .linear),
            Curve.illSettle,
            CAMediaTimingFunction(name: .easeOut)
        ]

        let scale = CAKeyframeAnimation(keyPath: "transform.scale")
        scale.values = [0.001, 1.5, 1.36, 1.42, 1.42, 1.42, 1.42, 0.94, 1.0]

        let rotation = CAKeyframeAnimation(keyPath: "transform.rotation.z")
        rotation.values = [0, 0, 0, 0, -rad(4), rad(4), 0, 0, 0]

        let moveY = CAKeyframeAnimation(keyPath: "transform.translation.y")
        moveY.values = [-10, -10, -10, -10, -10, -10, -10, 0, 0]

        [scale, rotation, moveY].forEach {
            $0.keyTimes = keyTimes
            $0.timingFunctions = timings
            $0.duration = 1.9
        }

        let group = CAAnimationGroup()
        group.animations = [scale, rotation, moveY]
        group.duration = 1.9
        schedule(group, on: illustrationView.layer, key: "ill", delay: 0.1)
    }

    private func playGlowAndRays() {
        let opacity = CAKeyframeAnimation(keyPath: "opacity")
        opacity.values = [0, 0.55, 0]
        opacity.keyTimes = [0, 0.4, 1]
        let scale = CAKeyframeAnimation(keyPath: "transform.scale")
        scale.values = [0.3, 1, 1.25]
        scale.keyTimes = [0, 0.4, 1]
        let glow = CAAnimationGroup()
        glow.animations = [opacity, scale]
        glow.duration = 1.1
        glow.timingFunction = CAMediaTimingFunction(name: .easeOut)
        schedule(glow, on: glowView.layer, key: "glow", delay: 0.15)

        for (index, ray) in rays.enumerated() {
            let angle = rad(Double(index) * 45)

            let move = CABasicAnimation(keyPath: "transform")
            move.fromValue = NSValue(caTransform3D: rayTransform(angle: angle, distance: 110, scaleY: 0.4))
            move.toValue = NSValue(caTransform3D: rayTransform(angle: angle, distance: 205, scaleY: 1))

            let fade = CAKeyframeAnimation(keyPath: "opacity")
            fade.values = [0, 1, 0]
            fade.keyTimes = [0, 0.3, 1]

            let group = CAAnimationGroup()
            group.animations = [move, fade]
            group.duration = 0.6
            group.timingFunction = CAMediaTimingFunction(name: .easeOut)

            schedule(group, on: ray.layer, key: "ray", delay: index % 2 == 1 ? 0.34 : 0.30)
        }
    }

    private func playTexts() {
        fadeUp(youLabel, delay: 1.6, duration: 0.4)
        pop(titleLabel, delay: 1.75, duration: 0.5)
        fadeUp(subtitleLabel, delay: 1.95, duration: 0.4)

        let draw = CABasicAnimation(keyPath: "strokeEnd")
        draw.fromValue = 0
        draw.toValue = 1
        draw.duration = 0.5
        draw.timingFunction = Curve.draw
        schedule(draw, on: dashedLine.layer, key: "draw", delay: 2.15)

        fadeUp(messageLabel, delay: 2.3, duration: 0.4)
        fadeUp(tagLabel, delay: 2.45, duration: 0.35)
    }

    private func playQuestionMark() {
        guard content.questionMark != nil else { return }
        let keyTimes: [NSNumber] = [0, 0.3, 0.6, 0.8, 1]
        let moveY = CAKeyframeAnimation(keyPath: "transform.translation.y")
        moveY.values = [0, -6, 0, -2, 0]
        let rotation = CAKeyframeAnimation(keyPath: "transform.rotation.z")
        rotation.values = [0, -rad(10), rad(6), 0, 0]
        [moveY, rotation].forEach { $0.keyTimes = keyTimes }

        let group = CAAnimationGroup()
        group.animations = [moveY, rotation]
        group.duration = 0.6
        group.timingFunction = CAMediaTimingFunction(name: .easeOut)
        schedule(group, on: questionImageView.layer, key: "hop", delay: 2.2)
    }

    private func playReveal() {
        let center = cardView.convert(illustrationView.center, from: illustrationView.superview)
        let start = UIBezierPath(arcCenter: center, radius: 0.01, startAngle: 0, endAngle: .pi * 2, clockwise: true).cgPath
        let end = UIBezierPath(arcCenter: center, radius: 640, startAngle: 0, endAngle: .pi * 2, clockwise: true).cgPath

        let mask = CAShapeLayer()
        mask.frame = cardView.bounds
        mask.path = end
        cardView.layer.mask = mask

        let reveal = CABasicAnimation(keyPath: "path")
        reveal.fromValue = start
        reveal.toValue = end
        reveal.duration = 0.65
        reveal.timingFunction = Curve.reveal

        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self] in self?.cardView.layer.mask = nil }
        schedule(reveal, on: mask, key: "reveal", delay: 1.1)
        CATransaction.commit()
    }

    private func startFloat(delay: CFTimeInterval) {
        let float = CABasicAnimation(keyPath: "transform.translation.y")
        float.fromValue = 0
        float.toValue = -4
        float.duration = 1.2
        float.autoreverses = true
        float.repeatCount = .infinity
        float.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        schedule(float, on: floatView.layer, key: "float", delay: delay)
    }

    private func fadeUp(_ view: UIView, delay: CFTimeInterval, duration: CFTimeInterval) {
        let opacity = CABasicAnimation(keyPath: "opacity")
        opacity.fromValue = 0
        opacity.toValue = 1
        let move = CABasicAnimation(keyPath: "transform.translation.y")
        move.fromValue = 12
        move.toValue = 0
        [opacity, move].forEach { $0.timingFunction = Curve.ease }

        let group = CAAnimationGroup()
        group.animations = [opacity, move]
        group.duration = duration
        schedule(group, on: view.layer, key: "fadeUp", delay: delay)
    }

    private func pop(_ view: UIView, delay: CFTimeInterval, duration: CFTimeInterval) {
        let keyTimes: [NSNumber] = [0, 0.6, 1]
        let timings = [Curve.titlePop, Curve.titlePop]

        let opacity = CAKeyframeAnimation(keyPath: "opacity")
        opacity.values = [0, 1, 1]
        let scale = CAKeyframeAnimation(keyPath: "transform.scale")
        scale.values = [0.6, 1.07, 1.0]
        [opacity, scale].forEach {
            $0.keyTimes = keyTimes
            $0.timingFunctions = timings
        }

        let group = CAAnimationGroup()
        group.animations = [opacity, scale]
        group.duration = duration
        schedule(group, on: view.layer, key: "pop", delay: delay)
    }

    private func schedule(_ animation: CAAnimation, on layer: CALayer, key: String, delay: CFTimeInterval) {
        animation.beginTime = CACurrentMediaTime() + delay
        animation.fillMode = .backwards
        layer.add(animation, forKey: key)
    }

    private func resetAnimations() {
        let layers: [CALayer] = [
            cardView.layer, illustrationView.layer, floatView.layer, questionImageView.layer,
            glowView.layer, youLabel.layer, titleLabel.layer, subtitleLabel.layer,
            dashedLine.layer, messageLabel.layer, tagLabel.layer
        ] + rays.map(\.layer)
        layers.forEach { $0.removeAllAnimations() }
        cardView.layer.mask = nil
    }

    private func rayTransform(angle: Double, distance: CGFloat, scaleY: CGFloat) -> CATransform3D {
        let s = CATransform3DMakeScale(1, scaleY, 1)
        let t = CATransform3DMakeTranslation(0, -distance, 0)
        let r = CATransform3DMakeRotation(CGFloat(angle), 0, 0, 1)
        return CATransform3DConcat(CATransform3DConcat(s, t), r)
    }

    private func rad(_ degree: Double) -> Double { degree * .pi / 180 }

    private func styled(_ text: String, font: UIFont, color: UIColor, lineHeight: CGFloat) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        return NSAttributedString(string: text, attributes: [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph
        ])
    }
}

@MainActor
private enum Curve {
    static let ease = CAMediaTimingFunction(controlPoints: 0.25, 0.1, 0.25, 1)
    static let illPop = CAMediaTimingFunction(controlPoints: 0.2, 0.8, 0.3, 1)
    static let illSettle = CAMediaTimingFunction(controlPoints: 0.5, 0, 0.2, 1)
    static let reveal = CAMediaTimingFunction(controlPoints: 0.6, 0, 0.2, 1)
    static let titlePop = CAMediaTimingFunction(controlPoints: 0.2, 0.9, 0.3, 1.2)
    static let draw = CAMediaTimingFunction(controlPoints: 0.4, 0, 0.2, 1)
}

// MARK: - Level Configuration

enum WrapUpLevel {
    case freshStart
    case justVibing
    case onARoll
    case lockedIn
    case builtDifferent

    init(diaryCount: Int) {
        switch diaryCount {
        case ..<4: self = .freshStart
        case 4...10: self = .justVibing
        case 11...50: self = .onARoll
        case 51...99: self = .lockedIn
        default: self = .builtDifferent
        }
    }

    var title: String {
        switch self {
        case .freshStart: "Fresh Start"
        case .justVibing: "Just Vibing"
        case .onARoll: "On a Roll"
        case .lockedIn: "Locked in"
        case .builtDifferent: "Built Different"
        }
    }

    var subtitle: String {
        switch self {
        case .freshStart: "이제 막 시작한 기록러"
        case .justVibing: "내 속도로 천천히"
        case .onARoll: "흐름을 탄 기록러"
        case .lockedIn: "몰입한 기록러"
        case .builtDifferent: "차원이 다른 기록러"
        }
    }

    func message(nickname: String) -> String {
        switch self {
        case .freshStart: "첫 페이지가 \(nickname)님을 기다리고 있어요!"
        case .justVibing: "쓰고 싶은 날, 부담 없이 꺼내 쓰는 타입이에요"
        case .onARoll: "영어 일기가 일상에 자리 잡기 시작했어요"
        case .lockedIn: "한번 시작하면 멈추지 않는 꾸준함을 가졌어요"
        case .builtDifferent: "올해 하이링구얼을 가장 꽉 채워 쓴 사람 중 하나에요"
        }
    }

    var illustration: UIImage? {
        switch self {
        case .freshStart, .justVibing: UIImage(resource: .imgWrapupCard1Ios)
        case .onARoll: UIImage(resource: .imgWrapupCard2Ios)
        case .lockedIn: UIImage(resource: .imgWrapupCard3Ios)
        case .builtDifferent: UIImage(resource: .imgWrapupCard4Ios)
        }
    }

    var background: WrapUpLevelCardView.Content.Background {
        switch self {
        case .builtDifferent:
            .gradient(start: .nightCardGradientStart, end: .nightCardGradientEnd)
        default:
            .solid(UIColor(wrapUpHex: 0x487AFF))
        }
    }
}

extension WrapUpLevelCardView {

    static let shareCanvasSize = CGSize(width: 375, height: 667)

    @MainActor
    static func makeShareImage(content: Content, scale: CGFloat = 3) -> UIImage {
        let size = shareCanvasSize
        let card = WrapUpLevelCardView(content: content, cardTopInset: (size.height - 526) / 2)
        card.frame = CGRect(origin: .zero, size: size)
        card.showFinalState(floating: false)
        card.layoutIfNeeded()

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        return UIGraphicsImageRenderer(size: size, format: format).image { renderer in
            let context = renderer.cgContext
            context.setFillColor(UIColor(wrapUpHex: 0x0A1236).cgColor)
            context.fill(CGRect(origin: .zero, size: size))
            drawStars(in: context, size: size)
            card.drawHierarchy(in: card.bounds, afterScreenUpdates: true)
        }
    }

    private static func drawStars(in context: CGContext, size: CGSize) {
        for index in 0..<40 {
            let x = random(index * 3 + 7) * size.width
            let y = random(index * 3 + 8) * size.height
            let diameter = 1 + random(index * 3 + 9) * 1.8
            let alpha = 0.35 + random(index * 3 + 10) * 0.55
            context.setFillColor(UIColor.white.withAlphaComponent(alpha).cgColor)
            context.fillEllipse(in: CGRect(x: x, y: y, width: diameter, height: diameter))
        }
    }

    private static func random(_ seed: Int) -> CGFloat {
        let value = sin(Double(seed) * 12.9898) * 43758.5453
        return CGFloat(value - floor(value))
    }
}

enum WrapUpImageExporter {

    enum ExportError: Error {
        case permissionDenied
    }

    static func saveToPhotos(_ image: UIImage) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw ExportError.permissionDenied
        }

        nonisolated(unsafe) let unsafeImage = image
        try await PHPhotoLibrary.shared().performChanges {
            PHAssetChangeRequest.creationRequestForAsset(from: unsafeImage)
        }
    }

    @MainActor
    static func share(
        _ image: UIImage,
        from viewController: UIViewController,
        sourceView: UIView,
        onSavedToPhotos: (() -> Void)? = nil
    ) {
        let activity = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )

        activity.popoverPresentationController?.sourceView = sourceView

        activity.completionWithItemsHandler = { activityType, completed, _, _ in
            guard completed,
                  activityType == .saveToCameraRoll else {
                return
            }

            DispatchQueue.main.async {
                onSavedToPhotos?()
            }
        }

        viewController.present(activity, animated: true)
    }
}

private final class DashedLineView: UIView {
    override class var layerClass: AnyClass { CAShapeLayer.self }
    private var shapeLayer: CAShapeLayer { layer as! CAShapeLayer }

    override init(frame: CGRect) {
        super.init(frame: frame)
        shapeLayer.strokeColor = UIColor.white.withAlphaComponent(0.4).cgColor
        shapeLayer.fillColor = nil
        shapeLayer.lineWidth = 1
        shapeLayer.lineDashPattern = [6.06, 6.06]
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: bounds.midY))
        path.addLine(to: CGPoint(x: bounds.width, y: bounds.midY))
        shapeLayer.path = path.cgPath
    }
}

private final class RadialGlowView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        guard let gradient = layer as? CAGradientLayer else { return }
        gradient.type = .radial
        gradient.startPoint = CGPoint(x: 0.5, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        gradient.colors = [
            UIColor.white.withAlphaComponent(0.9).cgColor,
            UIColor(wrapUpHex: 0xC9D4FF, alpha: 0.35).cgColor,
            UIColor(wrapUpHex: 0xC9D4FF, alpha: 0).cgColor
        ]
        gradient.locations = [0, 0.64, 1]
        layer.opacity = 0
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

private extension UIColor {
    convenience init(wrapUpHex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((wrapUpHex >> 16) & 0xFF) / 255,
            green: CGFloat((wrapUpHex >> 8) & 0xFF) / 255,
            blue: CGFloat(wrapUpHex & 0xFF) / 255,
            alpha: alpha
        )
    }
}
