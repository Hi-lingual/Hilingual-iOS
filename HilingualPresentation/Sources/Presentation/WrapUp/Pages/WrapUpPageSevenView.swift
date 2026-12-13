//
//  WrapUpPageSevenView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/8/26.
//

import UIKit
import SnapKit

final class WrapUpPageSevenView: BaseUIView {

    struct Content {
        let nickname: String
        let hasDiaries: Bool

    }

    private enum Asset {
        static var pencil: UIImage { UIImage(resource: .imgLingguPenpenIos) }
        static var trail: UIImage { UIImage(resource: .imgPencilTrailIos) }

        static func cover(_ name: String) -> UIImage? {
            UIImage(named: "img_cover_\(name)", in: .module, compatibleWith: nil)
        }
    }

    private enum Timeline {
        static let messageFadeDelay: CFTimeInterval = 0.2
        static let cameraDelay: CFTimeInterval = 0.6
        static let cameraDuration: CFTimeInterval = 1.8
        static let navyDelay: CFTimeInterval = 0.7
        static let swapDelay: CFTimeInterval = 2.4
        static let riseDelay: CFTimeInterval = 2.6
        static let flyDelay: CFTimeInterval = 3.6
        static let trailDelay: CFTimeInterval = 5.0
        static let copyDelay: CFTimeInterval = 5.1
        static let buttonsDelay: CFTimeInterval = 5.5
        static let interactionDelay: TimeInterval = 6.0
    }

    private struct WindowSpec {
        let id: Int
        let center: CGPoint
        let size: CGSize
        let rotation: CGFloat

        static let all: [WindowSpec] = [
            .init(id: 1, center: CGPoint(x: 64.62, y: 217.60), size: CGSize(width: 51, height: 71.4), rotation: -3),
            .init(id: 2, center: CGPoint(x: 240.58, y: 220.15), size: CGSize(width: 52.7, height: 73.1), rotation: 5),
            .init(id: 3, center: CGPoint(x: 242.28, y: 300.05), size: CGSize(width: 52.7, height: 52.7), rotation: 0),
            .init(id: 4, center: CGPoint(x: 154.72, y: 215.90), size: CGSize(width: 71.4, height: 85), rotation: -2),
            .init(id: 5, center: CGPoint(x: 70.57, y: 300.05), size: CGSize(width: 49.3, height: 49.3), rotation: 6),
            .init(id: 6, center: CGPoint(x: 156.42, y: 121.55), size: CGSize(width: 88.4, height: 52.7), rotation: 2)
        ]
    }

    var onPrimaryTap: (() -> Void)?
    var onCloseTap: (() -> Void)?

    var isNavigationLocked: Bool {
        isPlaying
    }

    private var stageScale: CGFloat {
        guard let host = superview, host.bounds.width > 0 else { return 1 }

        return max(
            host.bounds.width / stageSize.width,
            host.bounds.height / stageSize.height
        )
    }

    private var wrapUpYear: Int {
        let components = Calendar.current.dateComponents([.year, .month], from: Date())
        let year = components.year ?? 0

        return components.month == 1 ? year - 1 : year
    }

    private let content: Content
    private var isPlaying = false
    private var interactionWorkItem: DispatchWorkItem?

    private let designTop: CGFloat = 125
    private let sealShiftY: CGFloat = -21
    private let stageSize = CGSize(width: 375, height: 812)
    private let worldSize = CGSize(width: 375, height: 2012)
    private let worldRestY: CGFloat = -380
    private let worldStartY: CGFloat = -1200

    private let stage = UIView()
    private let worldCamView = UIView()
    private let worldView = UIView()
    private let starsView = WrapUpParticleView(style: .stars)
    private let houseView = UIView()
    private let smallMailboxView = WrapUpMailboxView(size: CGSize(width: 52.87, height: 75.31), variant: .sealed)
    private let navyView = UIView()
    private let bigCamView = UIView()
    private let bigView = UIView()
    private let bigMailboxView = WrapUpMailboxView(size: CGSize(width: 514.8, height: 733.3), variant: .sealed)
    private let frontCamView = UIView()
    private let frontWorldView = UIView()
    private let messageLabel = UILabel()
    private let flyView = UIView()
    private let floatView = UIView()
    private let pencilImageView = UIImageView()
    private let trailImageView = UIImageView()
    private let copyView = UIView()
    private let buttonsView = UIView()
    private let primaryButton = UIButton(type: .custom)
    private let closeButton = UIButton(type: .custom)

    private static let camFrames: [(x: CGFloat, y: CGFloat, scale: CGFloat)] = [
        (-3122.37, -5763.87, 9.73709),
        (-3114.65, -5749.61, 9.71547),
        (-3061.05, -5650.67, 9.56549),
        (-2919.69, -5389.73, 9.16995),
        (-2660.98, -4912.16, 8.44603),
        (-2278.29, -4205.70, 7.37516),
        (-1795.66, -3314.78, 6.02466),
        (-1266.17, -2337.33, 4.54301),
        (-757.78, -1398.85, 3.12043),
        (-408.58, -754.24, 2.14331),
        (-220.21, -406.51, 1.61621),
        (-114.45, -211.27, 1.32026),
        (-54.63, -100.84, 1.15286),
        (-22.10, -40.80, 1.06185),
        (-6.41, -11.83, 1.01794),
        (-0.80, -1.47, 1.00223),
        (0.00, 0.00, 1.00000)
    ]

    private static let bigFrames: [(x: CGFloat, y: CGFloat, scale: CGFloat)] = [
        (0.00, 0.00, 1.00000),
        (0.79, 1.46, 0.99778),
        (6.30, 11.63, 0.98238),
        (20.82, 38.42, 0.94175),
        (47.38, 87.47, 0.86741),
        (86.69, 160.02, 0.75743),
        (136.25, 251.52, 0.61873),
        (190.63, 351.91, 0.46657),
        (242.84, 448.29, 0.32047),
        (278.71, 514.49, 0.22012),
        (298.05, 550.20, 0.16598),
        (308.91, 570.25, 0.13559),
        (315.06, 581.59, 0.11840),
        (318.40, 587.76, 0.10905),
        (320.01, 590.73, 0.10454),
        (320.59, 591.80, 0.10293),
        (320.67, 591.95, 0.10270)
    ]

    init(content: Content) {
        self.content = content
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        if window != nil, !isPlaying {
            startLoops()
        }
    }

    override func setUI() {
        backgroundColor = .clear
        clipsToBounds = true

        addSubview(stage)
        stage.clipsToBounds = false
        stage.alpha = 0

        setUpWorld()
        setUpNavy()
        setUpBigMailbox()
        setUpFront()
        setUpMessage()
        setUpFly()
        setUpCopy()
        setUpButtons()

        stage.addSubviews(
            worldCamView,
            navyView,
            bigCamView,
            frontCamView,
            messageLabel,
            flyView,
            copyView,
            buttonsView
        )

        applyEndState()
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        guard superview != nil else { return }

        let scale = stageScale

        stage.transform = .identity
        stage.layer.anchorPoint = CGPoint(x: 0.5, y: 0)
        stage.bounds = CGRect(origin: .zero, size: stageSize)
        stage.center = CGPoint(x: bounds.midX, y: -frame.minY)
        stage.transform = CGAffineTransform(scaleX: scale, y: scale)
    }

    // MARK: - Public

    func play() {
        superview?.layoutIfNeeded()

        isPlaying = true
        interactionWorkItem?.cancel()
        buttonsView.isUserInteractionEnabled = false

        removeAllAnimations()
        startLoops()

        let start = CACurrentMediaTime()

        schedule(
            makeStageAnimation(),
            on: stage.layer,
            key: "stage",
            start: start,
            delay: Timeline.cameraDelay
        )

        schedule(
            makeFadeAnimation(from: 1, to: 0, duration: 0.4, timing: .easeOut),
            on: messageLabel.layer,
            key: "message",
            start: start,
            delay: Timeline.messageFadeDelay
        )

        schedule(
            makeKeyframeAnimation(Self.camFrames),
            on: worldCamView.layer,
            key: "camera",
            start: start,
            delay: Timeline.cameraDelay
        )

        schedule(
            makeKeyframeAnimation(Self.camFrames),
            on: frontCamView.layer,
            key: "camera",
            start: start,
            delay: Timeline.cameraDelay
        )

        schedule(
            makeKeyframeAnimation(makeBigFrames()),
            on: bigView.layer,
            key: "big",
            start: start,
            delay: Timeline.cameraDelay
        )

        schedule(
            makeFadeAnimation(from: 1, to: 0, duration: 0.6, timing: .easeInEaseOut),
            on: navyView.layer,
            key: "navy",
            start: start,
            delay: Timeline.navyDelay
        )

        schedule(
            makeFadeAnimation(from: 0, to: 1, duration: 0.6, timing: .easeInEaseOut),
            on: frontCamView.layer,
            key: "front",
            start: start,
            delay: Timeline.navyDelay
        )

        schedule(
            makeFadeAnimation(from: 1, to: 0, duration: 0.01, timing: .linear),
            on: bigCamView.layer,
            key: "bigHide",
            start: start,
            delay: Timeline.swapDelay
        )

        schedule(
            makeFadeAnimation(from: 0, to: 1, duration: 0.01, timing: .linear),
            on: smallMailboxView.layer,
            key: "smallShow",
            start: start,
            delay: Timeline.swapDelay
        )

        schedule(
            makeGlowAnimation(),
            on: smallMailboxView.layer,
            key: "smallGlow",
            start: start,
            delay: Timeline.swapDelay
        )

        schedule(
            makeRiseAnimation(),
            on: worldView.layer,
            key: "rise",
            start: start,
            delay: Timeline.riseDelay
        )

        schedule(
            makeRiseAnimation(),
            on: frontWorldView.layer,
            key: "rise",
            start: start,
            delay: Timeline.riseDelay
        )

        schedule(
            makeFlyAnimation(),
            on: flyView.layer,
            key: "fly",
            start: start,
            delay: Timeline.flyDelay
        )

        schedule(
            makeFadeAnimation(from: 0, to: 1, duration: 0.8, timing: .easeOut),
            on: trailImageView.layer,
            key: "trail",
            start: start,
            delay: Timeline.trailDelay
        )

        schedule(
            makeFadeUpAnimation(),
            on: copyView.layer,
            key: "copy",
            start: start,
            delay: Timeline.copyDelay
        )

        schedule(
            makeFadeUpAnimation(),
            on: buttonsView.layer,
            key: "buttons",
            start: start,
            delay: Timeline.buttonsDelay
        )

        stage.alpha = 1

        let workItem = DispatchWorkItem { [weak self] in
            self?.isPlaying = false
            self?.buttonsView.isUserInteractionEnabled = true
        }

        interactionWorkItem = workItem

        DispatchQueue.main.asyncAfter(
            deadline: .now() + Timeline.interactionDelay,
            execute: workItem
        )
    }

    // MARK: - Setup

    private func setUpWorld() {
        worldCamView.layer.anchorPoint = .zero
        worldCamView.frame = CGRect(origin: .zero, size: stageSize)

        worldView.frame = CGRect(origin: .zero, size: worldSize)
        worldView.layer.transform = CATransform3DMakeTranslation(0, worldRestY, 0)

        starsView.frame = CGRect(x: 0, y: 0, width: 375, height: 1250)
        starsView.update(time: 0)
        worldView.addSubview(starsView)

        addCoverImage("scenery", frame: CGRect(x: -70, y: 1569, width: 515, height: 406), to: worldView)

        houseView.frame = CGRect(x: 32, y: 1536, width: 312, height: 357)
        worldView.addSubview(houseView)

        let houseImageView = UIImageView(image: Asset.cover("house"))
        houseImageView.frame = CGRect(x: 0, y: -8, width: 312, height: 365)
        houseView.addSubview(houseImageView)

        for window in WindowSpec.all {
            addShutters(of: window)
        }

        smallMailboxView.contentMode = .scaleToFill
        smallMailboxView.frame = CGRect(x: 313.52, y: 1813.62, width: 52.87, height: 75.31)
        smallMailboxView.layer.shadowColor = UIColor.white.cgColor
        smallMailboxView.layer.shadowOffset = .zero
        smallMailboxView.layer.shadowRadius = 4
        smallMailboxView.layer.shadowOpacity = 0.69
        worldView.addSubview(smallMailboxView)

        addForeground(to: worldView)
        worldCamView.addSubview(worldView)
    }

    private func addForeground(to parent: UIView) {
        addCoverImage("ground", frame: CGRect(x: 0, y: 1863, width: 375, height: 260), to: parent)
        addCoverImage("tree_big", frame: CGRect(x: 3, y: 1804, width: 44, height: 72), to: parent)
        addCoverImage("tree_small", frame: CGRect(x: 300, y: 1841, width: 28, height: 46), to: parent)
        addCoverImage("snowman", frame: CGRect(x: 24, y: 1845, width: 34, height: 44), to: parent)
    }

    private func addCoverImage(_ name: String, frame: CGRect, to parent: UIView) {
        let imageView = UIImageView(image: Asset.cover(name))
        imageView.frame = frame
        parent.addSubview(imageView)
    }

    private func addShutters(of window: WindowSpec) {
        let container = UIView(frame: CGRect(origin: .zero, size: window.size))
        container.center = window.center
        container.transform = CGAffineTransform(rotationAngle: window.rotation * .pi / 180)
        houseView.addSubview(container)

        if window.id == 6 {
            let half = window.size.width / 2 + 0.425
            addShutter("shutter_6_left", frame: CGRect(x: 0, y: 0, width: half, height: window.size.height), to: container)
            addShutter(
                "shutter_6_right",
                frame: CGRect(x: window.size.width - half, y: 0, width: half, height: window.size.height),
                to: container
            )
        } else {
            addShutter("shutter_\(window.id)", frame: container.bounds, to: container)
        }
    }

    private func addShutter(_ name: String, frame: CGRect, to parent: UIView) {
        let imageView = UIImageView(image: Asset.cover(name))
        imageView.frame = frame
        parent.addSubview(imageView)
    }

    private func setUpNavy() {
        navyView.backgroundColor = .nightBase
        navyView.frame = CGRect(x: -400, y: -400, width: 1175, height: 1612)
        navyView.alpha = 0
        navyView.isUserInteractionEnabled = false
    }

    private func setUpBigMailbox() {
        bigCamView.layer.anchorPoint = .zero
        bigCamView.frame = CGRect(origin: .zero, size: stageSize)
        bigCamView.alpha = 0
        bigCamView.isUserInteractionEnabled = false

        bigView.layer.anchorPoint = .zero
        bigView.frame = CGRect(origin: .zero, size: stageSize)

        if let last = Self.bigFrames.last {
            bigView.layer.transform = makeTransform(last)
        }

        bigMailboxView.contentMode = .scaleToFill
        bigMailboxView.frame = CGRect(x: -69.6, y: 211.0, width: 514.8, height: 733.3)

        bigView.addSubview(bigMailboxView)
        bigCamView.addSubview(bigView)
    }

    private func setUpFront() {
        frontCamView.layer.anchorPoint = .zero
        frontCamView.frame = CGRect(origin: .zero, size: stageSize)
        frontCamView.isUserInteractionEnabled = false

        frontWorldView.frame = CGRect(origin: .zero, size: worldSize)
        frontWorldView.layer.transform = CATransform3DMakeTranslation(0, worldRestY, 0)

        addForeground(to: frontWorldView)

        frontCamView.addSubview(frontWorldView)
    }

    private func setUpMessage() {
        let label = makeLabel(
            "\(wrapUpYear)년 타임캡슐이\n보관되었어요",
            font: UIFont.pretendard(.display_ko_eb_28),
            lineHeight: 36,
            lines: 2
        )

        messageLabel.numberOfLines = 2
        messageLabel.attributedText = label.attributedText
        messageLabel.textAlignment = .center
        messageLabel.frame = CGRect(x: 0, y: 554 + sealShiftY, width: stageSize.width, height: 72)
        messageLabel.alpha = 0
        messageLabel.isUserInteractionEnabled = false
    }

    private func setUpFly() {
        flyView.frame = CGRect(x: 89.5, y: 248, width: 196, height: 126)
        flyView.isUserInteractionEnabled = false

        floatView.frame = CGRect(x: 0, y: 0, width: 196, height: 126)

        trailImageView.image = Asset.trail
        trailImageView.contentMode = .scaleToFill
        trailImageView.frame = CGRect(x: -92, y: -104, width: 120, height: 340)

        pencilImageView.image = Asset.pencil
        pencilImageView.contentMode = .scaleToFill
        pencilImageView.frame = CGRect(x: 0, y: 0, width: 196, height: 126)

        floatView.addSubview(trailImageView)
        floatView.addSubview(pencilImageView)
        flyView.addSubview(floatView)
    }

    private func setUpCopy() {
        let paleBlue = UIColor.mist

        let titleLabel: UILabel
        let subLabel: UILabel
        let titleHeight: CGFloat
        let gap: CGFloat

        if content.hasDiaries {
            let year = wrapUpYear + 1

            titleLabel = makeLabel(
                "See you in \(year)",
                font: .anton(.display_en_40),
                lineHeight: 42
            )
            subLabel = makeLabel(
                "연말결산은 어떠셨나요?\n더 나은 하이링구얼을 위해 의견을 들려주세요",
                font: .pretendard(.body_m_15),
                color: paleBlue,
                lineHeight: 22.5,
                lines: 2
            )
            titleHeight = 42
            gap = 14
        } else {
            titleLabel = makeLabel(
                "아직 \(content.nickname)의\n이야기가 비어있어요!",
                font: .pretendard(.display_ko_eb_28),
                lineHeight: 36.4,
                lines: 2
            )
            subLabel = makeLabel(
                "첫 일기를 쓰면 내년 결산에\n\(content.nickname)님의 기록이 담겨요!",
                font: .pretendard(.body_m_15),
                color: paleBlue,
                lineHeight: 22.5,
                lines: 2
            )
            titleHeight = 72.8
            gap = 13.2
        }

        let titlePadding: CGFloat = 12

        copyView.frame = CGRect(x: 0, y: 405, width: 375, height: titleHeight + gap + 45)
        titleLabel.frame = CGRect(
            x: 0,
            y: -titlePadding,
            width: 375,
            height: titleHeight + titlePadding * 2
        )
        subLabel.frame = CGRect(x: 0, y: titleHeight + gap, width: 375, height: 45)

        copyView.addSubviews(titleLabel, subLabel)

        let tap = UITapGestureRecognizer(target: self, action: #selector(copyDidTap))
        copyView.addGestureRecognizer(tap)
    }

    private func setUpButtons() {
        buttonsView.frame = CGRect(x: 16, y: 665, width: 343, height: 107.5)

        primaryButton.setTitle(content.hasDiaries ? "설문 참여하기" : "첫 일기 쓰러가기", for: .normal)
        primaryButton.setTitleColor(.white, for: .normal)
        primaryButton.titleLabel?.font = .pretendard(.body_m_16)
        primaryButton.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        primaryButton.layer.cornerRadius = 8
        primaryButton.layer.borderWidth = 1
        primaryButton.layer.borderColor = UIColor.white.cgColor
        primaryButton.frame = CGRect(x: 0, y: 0, width: 343, height: 58)
        primaryButton.addTarget(self, action: #selector(primaryDidTap), for: .touchUpInside)

        closeButton.setTitle("닫기", for: .normal)
        closeButton.setTitleColor(color(0x8D9BD6), for: .normal)
        closeButton.titleLabel?.font = .pretendard(.body_m_15)
        closeButton.frame = CGRect(x: 0, y: 63.5, width: 343, height: 44)
        closeButton.addTarget(self, action: #selector(closeDidTap), for: .touchUpInside)

        buttonsView.addSubviews(primaryButton, closeButton)
    }

    // MARK: - State

    private func applyEndState() {
        removeAllAnimations()
        buttonsView.isUserInteractionEnabled = true
    }

    private func removeAllAnimations() {
        [
            stage.layer,
            worldCamView.layer,
            worldView.layer,
            navyView.layer,
            bigCamView.layer,
            bigView.layer,
            frontCamView.layer,
            frontWorldView.layer,
            messageLabel.layer,
            flyView.layer,
            floatView.layer,
            trailImageView.layer,
            copyView.layer,
            buttonsView.layer,
            smallMailboxView.layer
        ].forEach { $0.removeAllAnimations() }
    }

    private func startLoops() {
        let float = CABasicAnimation(keyPath: "transform")
        float.fromValue = NSValue(
            caTransform3D: CATransform3DRotate(CATransform3DIdentity, -3 * .pi / 180, 0, 0, 1)
        )
        float.toValue = NSValue(
            caTransform3D: CATransform3DRotate(
                CATransform3DMakeTranslation(6, -12, 0),
                2 * .pi / 180,
                0,
                0,
                1
            )
        )
        float.duration = 2.1
        float.autoreverses = true
        float.repeatCount = .infinity
        float.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        floatView.layer.add(float, forKey: "float")
    }

    // MARK: - Animation Builders

    private func schedule(
        _ animation: CAAnimation,
        on layer: CALayer,
        key: String,
        start: CFTimeInterval,
        delay: CFTimeInterval
    ) {
        animation.beginTime = layer.convertTime(start + delay, from: nil)
        animation.fillMode = .backwards
        layer.add(animation, forKey: key)
    }

    private func makeTransform(
        _ frame: (x: CGFloat, y: CGFloat, scale: CGFloat)
    ) -> CATransform3D {
        CATransform3DScale(
            CATransform3DMakeTranslation(frame.x, frame.y, 0),
            frame.scale,
            frame.scale,
            1
        )
    }

    private func makeStageAnimation() -> CABasicAnimation {
        let scale = stageScale

        let animation = CABasicAnimation(keyPath: "transform")
        animation.fromValue = NSValue(
            caTransform3D: CATransform3DMakeTranslation(0, frame.minY - designTop, 0)
        )
        animation.toValue = NSValue(
            caTransform3D: CATransform3DMakeScale(scale, scale, 1)
        )
        animation.duration = 0.8
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        return animation
    }

    private func makeBigFrames() -> [(x: CGFloat, y: CGFloat, scale: CGFloat)] {
        let zoom: CGFloat = 1.767
        let base = CGPoint(x: -69.6, y: 211.0)
        let scale = 291 * zoom / 514.8

        let start = (
            x: 42 * zoom - 143.5004 - scale * base.x,
            y: 244 * zoom - 219.9228 + sealShiftY - scale * base.y,
            scale: scale
        )

        let rampCount = 4

        return Self.bigFrames.enumerated().map { index, frame in
            guard index < rampCount else { return frame }

            let weight = 1 - CGFloat(index) / CGFloat(rampCount)

            return (
                x: frame.x + (start.x - Self.bigFrames[0].x) * weight,
                y: frame.y + (start.y - Self.bigFrames[0].y) * weight,
                scale: frame.scale + (start.scale - Self.bigFrames[0].scale) * weight
            )
        }
    }

    private func makeKeyframeAnimation(
        _ frames: [(x: CGFloat, y: CGFloat, scale: CGFloat)]
    ) -> CAKeyframeAnimation {
        let animation = CAKeyframeAnimation(keyPath: "transform")
        animation.values = frames.map { NSValue(caTransform3D: makeTransform($0)) }
        animation.keyTimes = frames.indices.map {
            NSNumber(value: Double($0) / Double(frames.count - 1))
        }
        animation.calculationMode = .linear
        animation.duration = Timeline.cameraDuration
        return animation
    }

    private func makeFadeAnimation(
        from: Float,
        to: Float,
        duration: CFTimeInterval,
        timing: CAMediaTimingFunctionName
    ) -> CABasicAnimation {
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = from
        animation.toValue = to
        animation.duration = duration
        animation.timingFunction = CAMediaTimingFunction(name: timing)
        return animation
    }

    private func makeGlowAnimation() -> CABasicAnimation {
        let animation = CABasicAnimation(keyPath: "shadowOpacity")
        animation.fromValue = 0
        animation.toValue = 0.69
        animation.duration = 0.7
        animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        return animation
    }

    private func makeRiseAnimation() -> CABasicAnimation {
        let animation = CABasicAnimation(keyPath: "transform.translation.y")
        animation.fromValue = worldStartY
        animation.toValue = worldRestY
        animation.duration = 2.4
        animation.timingFunction = CAMediaTimingFunction(controlPoints: 0.45, 0, 0.2, 1)
        return animation
    }

    private func makeFlyAnimation() -> CAAnimationGroup {
        let curve = CAMediaTimingFunction(controlPoints: 0.2, 0.7, 0.3, 1)

        let move = CABasicAnimation(keyPath: "transform")
        move.fromValue = NSValue(
            caTransform3D: CATransform3DRotate(
                CATransform3DMakeTranslation(-250, 380, 0),
                -14 * .pi / 180,
                0,
                0,
                1
            )
        )
        move.toValue = NSValue(caTransform3D: CATransform3DIdentity)
        move.duration = 1.8
        move.timingFunction = curve

        let fade = CAKeyframeAnimation(keyPath: "opacity")
        fade.values = [0, 1, 1]
        fade.keyTimes = [0, 0.2, 1]
        fade.timingFunctions = [curve, curve]
        fade.duration = 1.8

        let group = CAAnimationGroup()
        group.animations = [move, fade]
        group.duration = 1.8
        return group
    }

    private func makeFadeUpAnimation() -> CAAnimationGroup {
        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 0
        fade.toValue = 1
        fade.duration = 0.5
        fade.timingFunction = CAMediaTimingFunction(name: .easeOut)

        let rise = CABasicAnimation(keyPath: "transform.translation.y")
        rise.fromValue = 10
        rise.toValue = 0
        rise.duration = 0.5
        rise.timingFunction = CAMediaTimingFunction(name: .easeOut)

        let group = CAAnimationGroup()
        group.animations = [fade, rise]
        group.duration = 0.5
        return group
    }

    // MARK: - Helpers

    private func makeLabel(
        _ text: String,
        font: UIFont,
        color: UIColor = .white,
        lineHeight: CGFloat,
        lines: Int = 1
    ) -> UILabel {
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        paragraph.alignment = .center

        let label = UILabel()
        label.numberOfLines = lines
        label.textAlignment = .center
        label.attributedText = NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: color,
                .paragraphStyle: paragraph
            ]
        )

        return label
    }

    private func color(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255.0,
            green: CGFloat((hex >> 8) & 0xFF) / 255.0,
            blue: CGFloat(hex & 0xFF) / 255.0,
            alpha: 1
        )
    }

    // MARK: - Actions

    @objc private func primaryDidTap() {
        onPrimaryTap?()
    }

    @objc private func closeDidTap() {
        onCloseTap?()
    }

    @objc private func copyDidTap() {
        guard !isPlaying else { return }
        play()
    }
}
