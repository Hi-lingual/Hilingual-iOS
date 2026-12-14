//
//  WrapUpView.swift
//  HilingualPresentation
//
//  Created by youngseo on 11/28/26.
//

import UIKit
import SnapKit

final class WrapUpView: BaseUIView {

    // MARK: - Public Callback

    var onClose: (() -> Void)?
    var onStart: (() -> Void)?

    // MARK: - Properties

    private let skyLayer: CAGradientLayer = {
        let layer = CAGradientLayer.gradient(.nightSky)
        layer.colors = [
            UIColor.black.cgColor,
            UIColor(red: 1 / 255, green: 2 / 255, blue: 10 / 255, alpha: 1).cgColor,
            UIColor(red: 3 / 255, green: 6 / 255, blue: 26 / 255, alpha: 1).cgColor,
            UIColor.nightSky0.cgColor, UIColor.nightSky34.cgColor,
            UIColor.nightSky72.cgColor, UIColor.nightSky100.cgColor
        ]
        let locations: [Double] = [0, 420 / 2012.0, 820 / 2012.0, 1200 / 2012.0,
                                   1476.1 / 2012, 1784.6 / 2012, 1]
        layer.locations = locations.map { NSNumber(value: $0) }
        return layer
    }()
    private var displayLink: CADisplayLink?
    private var introStart: CFTimeInterval = 0
    private var windowViews: [WrapUpWindowView] = []
    private var titleLabels: [UILabel] = []
    private lazy var animationTarget = WrapUpAnimationTarget(view: self)

    // MARK: - UI Components

    private let sceneView = UIView()
    private let worldView = UIView()
    private let worldFrontView = UIView()
    private let houseView = UIView()
    private let starsView = WrapUpParticleView(style: .stars)
    private let snowView = WrapUpParticleView(style: .snow)

    private let logoImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(resource: .imgLogoSmallIos))
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    let closeButton: UIButton = {
        let button = UIButton()
        button.setImage(UIImage(resource: .icClose24WIos), for: .normal)
        return button
    }()

    let startButton: CTAButton = {
        let button = CTAButton(style: .TextButton("시작하기"))
        button.backgroundColor = .nightCard
        return button
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.attributedText = .oswald(.label_sb_13, text: "2026 HILINGUAL REPORT")
        label.textColor = .mist
        label.textAlignment = .center
        return label
    }()

    private let titleStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 0
        return stackView
    }()

    private let tooltip: WrapUpToolTip = {
        let tooltip = WrapUpToolTip()
        tooltip.configure(text: "창문을 열어보세요!", type: .icon)
        return tooltip
    }()

    // MARK: - Lifecycle

    override func layoutSubviews() {
        super.layoutSubviews()

        sceneView.bounds = CGRect(x: 0, y: 0, width: 375, height: 812)
        sceneView.center = CGPoint(x: bounds.midX, y: bounds.midY)
        let scale = min(bounds.width / 375, bounds.height / 812)
        sceneView.transform = CGAffineTransform(scaleX: scale, y: scale)
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            stopAnimation()
        } else {
            replayIntro()
            startAnimation()
        }
    }

    deinit {
        displayLink?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Setup Methods

    override func setUI() {
        backgroundColor = .nightBase
        clipsToBounds = true
        sceneView.clipsToBounds = true
        addSubviews(sceneView, logoImageView, closeButton, startButton)
        sceneView.addSubviews(worldView, snowView, worldFrontView, subtitleLabel, titleStackView, tooltip)

        worldView.backgroundColor = .nightSky0
        skyLayer.frame = CGRect(x: 0, y: 0, width: 375, height: 2012)
        worldView.layer.addSublayer(skyLayer)
        worldView.addSubview(starsView)

        setWorld()
        setTitle()

        closeButton.addTarget(self, action: #selector(closeDidTap), for: .touchUpInside)
        startButton.addTarget(self, action: #selector(startDidTap), for: .touchUpInside)
        titleStackView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(replayIntro)))

        NotificationCenter.default.addObserver(
            self, selector: #selector(stopAnimation),
            name: UIApplication.didEnterBackgroundNotification, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(startAnimation),
            name: UIApplication.didBecomeActiveNotification, object: nil
        )
        NotificationCenter.default.addObserver(
            self, selector: #selector(motionSettingDidChange),
            name: UIAccessibility.reduceMotionStatusDidChangeNotification, object: nil
        )
        updateAnimation()
    }

    override func setLayout() {
        logoImageView.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(20)
            $0.centerY.equalTo(closeButton)
            $0.width.equalTo(100)
            $0.height.equalTo(25)
        }
        closeButton.snp.makeConstraints {
            $0.top.equalTo(safeAreaLayoutGuide)
            $0.trailing.equalToSuperview().inset(16)
            $0.size.equalTo(44)
        }
        startButton.snp.makeConstraints {
            $0.horizontalEdges.equalToSuperview().inset(16)
            $0.bottom.equalTo(safeAreaLayoutGuide).inset(16)
        }
        subtitleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(106)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(15.6)
        }
        titleStackView.snp.makeConstraints {
            $0.top.equalTo(subtitleLabel.snp.bottom).offset(12)
            $0.centerX.equalToSuperview()
        }
        tooltip.snp.makeConstraints {
            $0.top.equalToSuperview().offset(271)
            $0.centerX.equalToSuperview().offset(0.5)
        }
        worldView.bounds = CGRect(x: 0, y: 0, width: 375, height: 2012)
        worldView.center = CGPoint(x: 187.5, y: 1006)
        worldFrontView.bounds = CGRect(x: 0, y: 0, width: 375, height: 2012)
        worldFrontView.center = CGPoint(x: 187.5, y: 1006)
        starsView.frame = CGRect(x: 0, y: 0, width: 375, height: 1250)
        snowView.frame = CGRect(x: 0, y: 0, width: 375, height: 812)
    }

    private func setTitle() {
        for words in [["ENGLISH", "DIARY"], ["WRAP", "UP"]] {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 12
            for word in words {
                let label = UILabel()
                label.attributedText = .anton(.display_en_50, text: word)
                label.textColor = .white
                label.textAlignment = .center
                row.addArrangedSubview(label)
                titleLabels.append(label)
            }
            titleStackView.addArrangedSubview(row)
            row.snp.makeConstraints { $0.height.equalTo(51) }
        }
    }

    private func setWorld() {
        addImage(.imgCoverScenery, frame: CGRect(x: -70, y: 1569, width: 515, height: 406), to: worldView)
        houseView.frame = CGRect(x: 32, y: 1536, width: 312, height: 357)
        worldFrontView.addSubview(houseView)

        let houseImageView = UIImageView(image: UIImage(resource: .imgCoverHouse))
        houseImageView.frame = CGRect(x: 0, y: -8, width: 312, height: 365)
        houseView.addSubview(houseImageView)

        for spec in WrapUpWindowView.Spec.all {
            let windowView = WrapUpWindowView(spec: spec)
            houseView.addSubview(windowView)
            windowViews.append(windowView)
            windowView.addAction(UIAction { [weak windowView] _ in
                windowView?.open()
            }, for: .touchUpInside)
        }

        let mailboxView = WrapUpMailboxView(
            size: CGSize(width: 52.87, height: 75.31),
            variant: .sealed
        )
        mailboxView.frame = CGRect(x: 313.52, y: 1813.62, width: 52.87, height: 75.31)
        mailboxView.layer.shadowColor = UIColor.white.cgColor
        mailboxView.layer.shadowOffset = .zero
        mailboxView.layer.shadowRadius = 4
        mailboxView.layer.shadowOpacity = 0.69
        worldFrontView.addSubview(mailboxView)

        addImage(.imgCoverGround, frame: CGRect(x: 0, y: 1863, width: 375, height: 260), to: worldFrontView)
        addImage(.imgCoverTreeBig, frame: CGRect(x: 3, y: 1804, width: 44, height: 72), to: worldFrontView)
        addImage(.imgCoverTreeSmall, frame: CGRect(x: 300, y: 1841, width: 28, height: 46), to: worldFrontView)
        addImage(.imgCoverSnowman, frame: CGRect(x: 24, y: 1845, width: 34, height: 44), to: worldFrontView)
    }

    private func addImage(_ resource: ImageResource, frame: CGRect, to parent: UIView) {
        let imageView = UIImageView(image: UIImage(resource: resource))
        imageView.frame = frame
        parent.addSubview(imageView)
    }

    // MARK: - Actions

    @objc private func closeDidTap() { onClose?() }
    @objc private func startDidTap() { onStart?() }

    @objc private func replayIntro() {
        introStart = CACurrentMediaTime()
        updateAnimation()
        startAnimation()
    }

    @objc private func motionSettingDidChange() {
        windowViews.forEach { $0.resetAnimation() }
        updateAnimation()
        startAnimation()
    }

    // MARK: - Animation

    @objc private func startAnimation() {
        guard window != nil, displayLink == nil else { return }
        let link = CADisplayLink(target: animationTarget, selector: #selector(WrapUpAnimationTarget.tick))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 15, maximum: 30, preferred: 30)
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    @objc private func stopAnimation() {
        windowViews.forEach { $0.resetAnimation() }
        stopDisplayLink()
    }

    private func stopDisplayLink() {
        displayLink?.invalidate()
        displayLink = nil
    }

    fileprivate func updateAnimation() {
        let now = CACurrentMediaTime()
        let reduceMotion = UIAccessibility.isReduceMotionEnabled
        let elapsed = reduceMotion ? 6 : max(0, now - introStart)

        let skyOffset: Double
        if elapsed <= 0.408 {
            skyOffset = 0
        } else if elapsed < 3.06 {
            skyOffset = -1208 * smooth(progress(elapsed - 0.408, duration: 2.652))
        } else {
            skyOffset = -1208 + 8 * progress(elapsed - 3.06, duration: 0.34)
        }
        let worldTransform = CGAffineTransform(translationX: 0, y: skyOffset)
        worldView.transform = worldTransform
        worldFrontView.transform = worldTransform
        subtitleLabel.alpha = progress(elapsed - 3.2, duration: 0.4)

        for (index, label) in titleLabels.enumerated() {
            let delay = 3.4 + Double(index) * 0.15
            let scale = reduceMotion ? 1 : popProgress(elapsed - delay)
            label.transform = CGAffineTransform(translationX: 0, y: 25.5 * (1 - scale))
                .scaledBy(x: scale, y: scale)
            label.alpha = progress(elapsed - delay, duration: 0.27)
        }

        let scale = reduceMotion ? 1 : popProgress(elapsed - 4.4)
        let bob = elapsed >= 5 && !reduceMotion
            ? -2.5 + 2.5 * cos((elapsed - 5) * .pi * 2 / 1.6) : 0
        tooltip.transform = CGAffineTransform(translationX: 0, y: bob).scaledBy(x: scale, y: scale)
        tooltip.alpha = elapsed >= 4.4 ? 1 : 0
        startButton.alpha = progress(elapsed - 4.65, duration: 0.45)
        startButton.isEnabled = elapsed >= 4.65

        if reduceMotion || elapsed < 3.5 {
            starsView.update(time: reduceMotion ? 0 : now)
        }
        snowView.update(time: reduceMotion ? 0 : now)

        if reduceMotion {
            stopDisplayLink()
        }
    }

    private func progress(_ elapsed: Double, duration: Double) -> Double {
        min(max(elapsed / duration, 0), 1)
    }

    private func smooth(_ value: Double) -> Double {
        value * value * (3 - 2 * value)
    }

    private func popProgress(_ elapsed: Double) -> Double {
        let t = progress(elapsed, duration: 0.45)
        return t < 0.6
            ? 0.3 + 0.86 * smooth(t / 0.6)
            : 1.16 - 0.16 * smooth((t - 0.6) / 0.4)
    }
}

private final class WrapUpAnimationTarget: NSObject {
    weak var view: WrapUpView?

    init(view: WrapUpView) {
        self.view = view
    }

    @objc func tick() {
        view?.updateAnimation()
    }
}

private final class WrapUpWindowView: UIControl {

    // MARK: - Type

    struct Spec {
        let id: Int
        let center: CGPoint
        let size: CGSize
        let rotation: CGFloat

        static let all: [Spec] = [
            .init(id: 1, center: CGPoint(x: 64.62, y: 217.60), size: CGSize(width: 51, height: 71.4), rotation: -3),
            .init(id: 2, center: CGPoint(x: 240.58, y: 220.15), size: CGSize(width: 52.7, height: 73.1), rotation: 5),
            .init(id: 3, center: CGPoint(x: 242.28, y: 300.05), size: CGSize(width: 52.7, height: 52.7), rotation: 0),
            .init(id: 4, center: CGPoint(x: 154.72, y: 215.90), size: CGSize(width: 71.4, height: 85), rotation: -2),
            .init(id: 5, center: CGPoint(x: 70.57, y: 300.05), size: CGSize(width: 49.3, height: 49.3), rotation: 6),
            .init(id: 6, center: CGPoint(x: 156.42, y: 121.55), size: CGSize(width: 88.4, height: 52.7), rotation: 2)
        ]
    }

    // MARK: - Properties

    private let spec: Spec
    private let animationKey = "windowOpening"
    private let perspective: CGFloat = -1 / 272
    private var shutters: [(host: UIView, view: UIImageView, opensRight: Bool)] = []

    // MARK: - UI Components

    private let interiorContainer = UIView()
    private let interiorView = UIImageView()
    private let backgroundLayer = CAShapeLayer()

    // MARK: - Lifecycle

    init(spec: Spec) {
        self.spec = spec
        super.init(frame: CGRect(origin: .zero, size: spec.size))
        center = spec.center
        transform = CGAffineTransform(rotationAngle: spec.rotation * .pi / 180)
        setUI()
        setLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup Methods

    private func setUI() {
        backgroundLayer.fillColor = UIColor.nightSky34.cgColor
        backgroundLayer.opacity = 0
        layer.addSublayer(backgroundLayer)
        interiorContainer.clipsToBounds = true
        interiorContainer.isUserInteractionEnabled = false
        interiorContainer.layer.opacity = 0
        addSubview(interiorContainer)
        interiorView.image = UIImage(named: "img_cover_window_\(spec.id)", in: .module, compatibleWith: nil)
        interiorView.contentMode = .scaleToFill
        interiorContainer.addSubview(interiorView)
        if spec.id == 6 {
            addShutter(name: "img_cover_shutter_6_left", opensRight: false)
            addShutter(name: "img_cover_shutter_6_right", opensRight: true)
        } else {
            addShutter(name: "img_cover_shutter_\(spec.id)", opensRight: spec.id == 2 || spec.id == 3)
        }
    }

    private func setLayout() {
        let radius: CGFloat = spec.id == 2 || spec.id == 3 ? bounds.width / 2 : 3.4
        let corners: UIRectCorner = spec.id == 2 ? [.topLeft, .topRight] : .allCorners
        backgroundLayer.path = UIBezierPath(
            roundedRect: bounds, byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        ).cgPath
        interiorContainer.frame = bounds.insetBy(dx: 2.55, dy: 2.55)
        interiorContainer.layer.cornerRadius = spec.id == 3 ? interiorContainer.bounds.width / 2 : 1.7
        interiorView.frame = interiorContainer.bounds
        if spec.id == 6 {
            interiorView.contentMode = .scaleAspectFit
            interiorView.layer.anchorPoint = CGPoint(x: 0.5, y: 1)
            interiorView.bounds = CGRect(x: 0, y: 0, width: 74.8, height: 48.147)
            interiorView.layer.position = CGPoint(x: interiorContainer.bounds.midX, y: interiorContainer.bounds.height - 0.85)
            interiorView.transform = CGAffineTransform(translationX: 0, y: 15.3).scaledBy(x: 0.8, y: 0.8)
        }
        for shutter in shutters {
            let width = spec.id == 6 ? bounds.width / 2 + 0.425 : bounds.width
            let size = CGSize(width: width, height: bounds.height)
            let hingeX = shutter.opensRight ? width / 2 : -width / 2
            var projection = CATransform3DIdentity
            projection.m34 = perspective
            shutter.host.frame = CGRect(
                x: shutter.opensRight ? bounds.width - width : 0, y: 0,
                width: width, height: bounds.height
            )
            shutter.host.layer.sublayerTransform = CATransform3DConcat(
                CATransform3DConcat(CATransform3DMakeTranslation(-hingeX, 0, 0), projection),
                CATransform3DMakeTranslation(hingeX, 0, 0)
            )
            shutter.view.bounds = CGRect(origin: .zero, size: size)
            shutter.view.layer.anchorPoint = CGPoint(x: shutter.opensRight ? 1 : 0, y: 0.5)
            shutter.view.layer.position = CGPoint(x: shutter.opensRight ? width : 0, y: size.height / 2)
            shutter.view.layer.allowsEdgeAntialiasing = true
            shutter.view.layer.minificationFilter = .trilinear
            shutter.view.layer.magnificationFilter = .linear
        }
    }

    private func addShutter(name: String, opensRight: Bool) {
        let host = UIView()
        host.isUserInteractionEnabled = false
        let imageView = UIImageView(image: UIImage(named: name, in: .module, compatibleWith: nil))
        host.addSubview(imageView)
        addSubview(host)
        shutters.append((host, imageView, opensRight))
    }

    // MARK: - Animation

    func open() {
        guard shutters.allSatisfy({ $0.view.layer.animation(forKey: animationKey) == nil }) else { return }
        let duration: Double = spec.id == 6 ? 3 : 1.8
        let openEnd: Double = spec.id == 6 ? 0.2 : 0.35
        let closeStart: Double = spec.id == 6 ? 0.8 : 0.65
        let reduceMotion = UIAccessibility.isReduceMotionEnabled
        let start = CACurrentMediaTime()

        for contentLayer in [backgroundLayer, interiorContainer.layer] {
            let visibility = CABasicAnimation(keyPath: "opacity")
            visibility.fromValue = 1
            visibility.toValue = 1
            visibility.duration = duration
            visibility.beginTime = contentLayer.convertTime(start, from: nil)
            contentLayer.add(visibility, forKey: animationKey)
        }
        if spec.id == 6 {
            animateCharacter(duration: duration, start: start, reduceMotion: reduceMotion)
        }

        for shutter in shutters {
            let animation: CAPropertyAnimation
            if reduceMotion {
                let visibility = CABasicAnimation(keyPath: "opacity")
                visibility.fromValue = 0
                visibility.toValue = 0
                animation = visibility
            } else {
                let angle: CGFloat = (shutter.opensRight ? 1 : -1) * 105 * .pi / 180
                let rotation = CAKeyframeAnimation(keyPath: "transform.rotation.y")
                rotation.values = [0, angle, angle, 0]
                rotation.keyTimes = [0, NSNumber(value: openEnd), NSNumber(value: closeStart), 1]
                let easing = CAMediaTimingFunction(name: .easeInEaseOut)
                rotation.timingFunctions = [easing, CAMediaTimingFunction(name: .linear), easing]
                animation = rotation
            }
            animation.duration = duration
            animation.beginTime = shutter.view.layer.convertTime(start, from: nil)
            shutter.view.layer.add(animation, forKey: animationKey)
        }
    }

    private func animateCharacter(duration: Double, start: CFTimeInterval, reduceMotion: Bool) {
        let keyTimes: [NSNumber] = [0, 0.2, 0.32, 0.4, 0.76, 0.9, 1]
        let translation = CAKeyframeAnimation(keyPath: "transform.translation.y")
        translation.values = reduceMotion ? [0, 0] : [15.3, 15.3, -2.55, 0, 0, 15.3, 15.3]
        translation.keyTimes = reduceMotion ? [0, 1] : keyTimes

        let scale = CAKeyframeAnimation(keyPath: "transform.scale")
        scale.values = reduceMotion ? [1, 1] : [0.8, 0.8, 1.04, 1, 1, 0.8, 0.8]
        scale.keyTimes = reduceMotion ? [0, 1] : keyTimes
        let easing = CAMediaTimingFunction(name: .easeInEaseOut)
        translation.timingFunctions = Array(repeating: easing, count: reduceMotion ? 1 : 6)
        scale.timingFunctions = translation.timingFunctions
        translation.duration = duration
        scale.duration = duration

        let group = CAAnimationGroup()
        group.animations = [translation, scale]
        group.duration = duration
        group.beginTime = interiorView.layer.convertTime(start, from: nil)
        interiorView.layer.add(group, forKey: animationKey)
    }

    func resetAnimation() {
        shutters.forEach { $0.view.layer.removeAnimation(forKey: animationKey) }
        backgroundLayer.removeAnimation(forKey: animationKey)
        interiorContainer.layer.removeAnimation(forKey: animationKey)
        interiorView.layer.removeAnimation(forKey: animationKey)
    }

}

final class WrapUpParticleView: UIView {

    enum Style {
        case stars
        case snow
    }

    // MARK: - Properties

    private let style: Style
    private var isAnimating = false
    private var starLayers: [(index: Int, layer: CALayer)] = []
    private var starSize: CGSize = .zero
    private var snowLayers: [CALayer] = []
    private var snowSize: CGSize = .zero
    private let starTwinkleKey = "starTwinkle"
    private let snowFallKey = "snowFall"
    private let snowSwayKey = "snowSway"

    // MARK: - Lifecycle

    init(style: Style) {
        self.style = style
        super.init(frame: .zero)
        backgroundColor = .clear
        isOpaque = false
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0 else { return }

        switch style {
        case .stars:
            guard bounds.size != starSize else { return }
            starSize = bounds.size
            buildStars()
        case .snow:
            guard bounds.size != snowSize else { return }
            snowSize = bounds.size
            buildSnow()
        }
    }

    // MARK: - Public Methods

    func update(time: CFTimeInterval) {
        isAnimating = time != 0
        switch style {
        case .stars: updateStars(animating: isAnimating)
        case .snow: updateSnow(animating: isAnimating)
        }
    }

    // MARK: - Stars

    private func buildStars() {
        starLayers.forEach { $0.layer.removeFromSuperlayer() }
        starLayers = (0..<80).compactMap { index in
            let x = random(index * 3 + 7) * bounds.width
            let y = pow(random(index * 3 + 8), 1.4) * 1250
            let diameter = 1 + random(index * 3 + 9) * 1.8
            guard y < 1190 else { return nil }

            let opacity = 0.95 - y / 1250 * 0.7
            let starLayer = CALayer()
            starLayer.frame = CGRect(x: x, y: y, width: diameter, height: diameter)
            starLayer.cornerRadius = diameter / 2
            starLayer.backgroundColor = UIColor.white.withAlphaComponent(opacity).cgColor
            layer.addSublayer(starLayer)
            return (index, starLayer)
        }
        updateStars(animating: isAnimating)
    }

    private func updateStars(animating: Bool) {
        for star in starLayers where star.index.isMultiple(of: 3) {
            guard animating else {
                star.layer.removeAnimation(forKey: starTwinkleKey)
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                star.layer.opacity = Float(0.6 + 0.4 * cos(Double(star.index)))
                CATransaction.commit()
                continue
            }
            guard star.layer.animation(forKey: starTwinkleKey) == nil else { continue }

            let twinkle = CABasicAnimation(keyPath: "opacity")
            twinkle.fromValue = Float(1)
            twinkle.toValue = Float(0.2)
            twinkle.duration = .pi / 2
            twinkle.timeOffset = Double(star.index) / 2
            twinkle.autoreverses = true
            twinkle.repeatCount = .infinity
            twinkle.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            star.layer.add(twinkle, forKey: starTwinkleKey)
        }
    }

    // MARK: - Snow

    private func tier(of index: Int) -> Int {
        index < 22 ? 0 : (index < 36 ? 1 : 2)
    }

    private func buildSnow() {
        snowLayers.forEach { $0.removeFromSuperlayer() }
        snowLayers = (0..<43).map { index in
            let level = tier(of: index)
            let diameter: CGFloat = [2, 3, 4.5][level]
            let opacity: CGFloat = [0.35, 0.6, 0.9][level]
            let snowLayer = CALayer()
            snowLayer.bounds = CGRect(x: 0, y: 0, width: diameter, height: diameter)
            snowLayer.cornerRadius = diameter / 2
            snowLayer.backgroundColor = UIColor.white.withAlphaComponent(opacity).cgColor
            snowLayer.position = CGPoint(
                x: random(index + 200) * bounds.width,
                y: -12 + random(index + 100) * (bounds.height + 24)
            )
            layer.addSublayer(snowLayer)
            return snowLayer
        }
    }

    private func updateSnow(animating: Bool) {
        for (index, snowLayer) in snowLayers.enumerated() {
            guard animating else {
                snowLayer.removeAllAnimations()
                continue
            }
            guard snowLayer.animation(forKey: snowFallKey) == nil else { continue }

            let level = tier(of: index)
            let duration: Double = [19, 14, 10][level]
            let amplitude: CGFloat = [4, 8, 12][level]

            let fall = CABasicAnimation(keyPath: "position.y")
            fall.fromValue = -12
            fall.toValue = bounds.height + 12
            fall.duration = duration
            fall.timeOffset = random(index + 100) * duration
            fall.repeatCount = .infinity
            snowLayer.add(fall, forKey: snowFallKey)

            let sway = CABasicAnimation(keyPath: "position.x")
            sway.fromValue = snowLayer.position.x - amplitude
            sway.toValue = snowLayer.position.x + amplitude
            sway.duration = .pi
            sway.autoreverses = true
            sway.repeatCount = .infinity
            sway.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            snowLayer.add(sway, forKey: snowSwayKey)
        }
    }

    private func random(_ seed: Int) -> Double {
        let value = sin(Double(seed) * 12.9898) * 43758.5453
        return value - floor(value)
    }
}
