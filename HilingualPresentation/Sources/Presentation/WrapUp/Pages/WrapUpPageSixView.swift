//
//  WrapUpPageSixView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/7/26.
//

import UIKit
import SnapKit

final class WrapUpPageSixView: BaseUIView, UITextViewDelegate, UIGestureRecognizerDelegate {

    struct Content {
        let nickname: String
        let isSealed: Bool


    }

    private enum State {
        case intro
        case compose
        case sealing
        case sealed
    }

    private enum Asset {
        static var illustration: UIImage { UIImage(resource: .imgWrapupTimecapsuleIos) }
        static var info: UIImage { UIImage(resource: .icInfo24Ios) }
    }

    var onSealRequested: ((String, @escaping @MainActor @Sendable (Bool) -> Void) -> Void)?

    var isNavigationLocked: Bool {
        state == .compose || state == .sealing || dialogView != nil
    }

    private let content: Content
    private var state: State
    private var dialogView: Dialog?
    private var timelineToken = 0
    private var noticeBoxView: UIView?
    private var sparkles: [(layer: CAShapeLayer, delay: TimeInterval)] = []

    private let designTop: CGFloat = 125
    private let sealShiftY: CGFloat = -21
    private let stageSize = CGSize(width: 375, height: 812)
    private let maxLength = 300
    private let blue = UIColor(red: 72.0 / 255.0, green: 122.0 / 255.0, blue: 255.0 / 255.0, alpha: 1)
    private let orange = UIColor(red: 255.0 / 255.0, green: 105.0 / 255.0, blue: 55.0 / 255.0, alpha: 1)

    private let stage = UIView()
    private let introGroup = UIView()
    private let composeGroup = UIView()
    private let cardView = UIView()
    private let openEnvelopeView = UIView()
    private let shakeView = UIView()
    private let camView = UIView()
    private let riseView = UIView()
    private let mailboxArtView = WrapUpMailboxView(size: CGSize(width: 291 * 1.767, height: 415 * 1.767), variant: .open)
    private let shutterView = UIView()
    private let keyholeLayer = CAShapeLayer()
    private let envClipView = UIView()
    private let envIntroView = UIView()
    private let envAView = UIView()
    private let envHView = UIView()
    private let envRotateView = UIView()
    private let envScaleView = UIView()
    private let envArtView = WrapUpEnvelopeView()
    private let burstView = UIView()
    private let ringLayer = CAShapeLayer()

    private let headerTitleLabel = UILabel()
    private let sealedLabel = UILabel()
    private let nickLabel = UILabel()
    private let placeholderLabel = UILabel()
    private let counterLabel = UILabel()
    private let textView = UITextView()
    private let ctaButton = UIButton(type: .custom)
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)

    init(content: Content) {
        self.content = content
        self.state = content.isSealed ? .sealed : .intro
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        if window != nil {
            startSparkles()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        guard let box = noticeBoxView, bounds.width > 0 else { return }

        let stageOffset = (bounds.width - stageSize.width) / 2

        box.frame = CGRect(
            x: 16 - stageOffset,
            y: 564,
            width: bounds.width - 32,
            height: 106
        )
    }

    override func setUI() {
        backgroundColor = .clear
        clipsToBounds = true

        addSubview(stage)
        addSubview(ctaButton)

        setUpIntro()
        setUpCompose()
        setUpSeal()
        setUpHeaderAndCTA()

        stage.addSubviews(
            introGroup,
            composeGroup,
            shakeView,
            envClipView,
            headerTitleLabel,
            burstView
        )

        if state == .sealed {
            applySealedAppearance()
        } else {
            composeGroup.alpha = 0
            composeGroup.isUserInteractionEnabled = false
            headerTitleLabel.alpha = 0
            shakeView.isHidden = true
            envClipView.isHidden = true
        }
    }

    override func setLayout() {
        stage.snp.makeConstraints {
            $0.top.equalToSuperview().offset(-designTop)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(stageSize)
        }

        ctaButton.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(58)
            $0.bottom.equalToSuperview().offset(-50)
        }
    }

    // MARK: - Helpers

    private func makeLabel(
        _ text: String,
        font: UIFont,
        color: UIColor = .white,
        lineHeight: CGFloat? = nil,
        lines: Int = 1,
        alignment: NSTextAlignment = .center
    ) -> UILabel {
        let label = UILabel()
        label.numberOfLines = lines
        label.textAlignment = alignment

        guard let lineHeight else {
            label.text = text
            label.font = font
            label.textColor = color
            return label
        }

        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        paragraph.alignment = alignment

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

    private func bezier(_ a: Float, _ b: Float, _ c: Float, _ d: Float) -> CAMediaTimingFunction {
        CAMediaTimingFunction(controlPoints: a, b, c, d)
    }

    private func schedule(after delay: TimeInterval, _ block: @escaping () -> Void) {
        let token = timelineToken

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self, token == self.timelineToken else { return }
            block()
        }
    }

    // MARK: - Intro

    private func setUpIntro() {
        introGroup.frame = CGRect(origin: .zero, size: stageSize)

        let titleLabel = makeLabel(
            "TIME CAPSULE",
            font: UIFont.anton(.display_en_14).withSize(44)
        )
        titleLabel.frame = CGRect(x: 0, y: 152, width: stageSize.width, height: 40)

        let illustrationView = UIImageView(image: Asset.illustration)
        illustrationView.contentMode = .scaleAspectFit
        illustrationView.frame = CGRect(x: 24, y: 221, width: 327, height: 180)

        let headline = makeLabel(
            "2026년의 나를\n기록해 주세요",
            font: UIFont.pretendard(.display_ko_eb_28),
            lines: 2
        )
        headline.frame = CGRect(x: 0, y: 428, width: stageSize.width, height: 72)

        let subLabel = makeLabel(
            "2027년 연말결산 때 보내드릴게요!",
            font: .pretendard(.body_m_15)
        )
        subLabel.frame = CGRect(x: 0, y: 515, width: stageSize.width, height: 20)

        let noticeBox = makeNoticeBox()
        noticeBoxView = noticeBox

        introGroup.addSubviews(
            titleLabel,
            illustrationView,
            headline,
            subLabel,
            noticeBox
        )

        let first = makeSparkle(center: CGPoint(x: 316.5, y: 306.5), side: 23)
        let second = makeSparkle(center: CGPoint(x: 57.5, y: 377.5), side: 15)

        introGroup.layer.addSublayer(first)
        introGroup.layer.addSublayer(second)

        sparkles = [
            (first, 0),
            (second, 0.9)
        ]
    }

    private func makeNoticeBox() -> UIView {
        let box = UIView(frame: CGRect(x: 16, y: 564, width: 343, height: 106))
        box.backgroundColor = color(0x142356)
        box.layer.cornerRadius = 8

        let icon = UIImageView(image: Asset.info.withRenderingMode(.alwaysTemplate))
        icon.tintColor = .white
        icon.contentMode = .scaleAspectFit
        icon.frame = CGRect(x: 14, y: 14, width: 20, height: 20)

        let title = makeLabel(
            "타임캡슐 유의사항",
            font: UIFont.pretendard(.body_sb_14),
            alignment: .left
        )
        title.frame = CGRect(x: 40.9, y: 14, width: 200, height: 20)

        box.addSubviews(icon, title)

        let items = [
            "최대 300자까지 작성 가능해요",
            "한 번만 작성 가능해요",
            "저장 후에는 수정하거나 삭제할 수 없어요"
        ]

        for (index, text) in items.enumerated() {
            let centerY = 49.6 + CGFloat(index) * 18

            let dot = UIView(frame: CGRect(x: 19.75, y: centerY - 1.2, width: 2.4, height: 2.4))
            dot.backgroundColor = color(0xE0E0E0)
            dot.layer.cornerRadius = 1.2

            let label = makeLabel(
                text,
                font: UIFont.pretendard(.cap_r_12),
                color: .gray200,
                alignment: .left
            )
            label.frame = CGRect(x: 30.5, y: centerY - 9, width: 290, height: 18)

            box.addSubviews(dot, label)
        }

        return box
    }

    private func makeSparkle(center: CGPoint, side: CGFloat) -> CAShapeLayer {
        let thickness = side * 3 / 23
        let length = side * 9 / 23

        let path = UIBezierPath()
        path.append(UIBezierPath(rect: CGRect(x: (side - thickness) / 2, y: 0, width: thickness, height: length)))
        path.append(UIBezierPath(rect: CGRect(x: (side - thickness) / 2, y: side - length, width: thickness, height: length)))
        path.append(UIBezierPath(rect: CGRect(x: 0, y: (side - thickness) / 2, width: length, height: thickness)))
        path.append(UIBezierPath(rect: CGRect(x: side - length, y: (side - thickness) / 2, width: length, height: thickness)))

        let layer = CAShapeLayer()
        layer.bounds = CGRect(x: 0, y: 0, width: side, height: side)
        layer.position = center
        layer.path = path.cgPath
        layer.fillColor = UIColor.white.cgColor

        return layer
    }

    private func startSparkles() {
        let now = CACurrentMediaTime()

        for item in sparkles {
            item.layer.removeAllAnimations()

            guard !UIAccessibility.isReduceMotionEnabled else { continue }

            let opacity = CABasicAnimation(keyPath: "opacity")
            opacity.fromValue = Float(0.15)
            opacity.toValue = Float(1)

            let scale = CABasicAnimation(keyPath: "transform.scale")
            scale.fromValue = 0.5
            scale.toValue = 1.12

            [opacity, scale].forEach {
                $0.duration = 0.9
                $0.autoreverses = true
                $0.repeatCount = .infinity
                $0.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                $0.beginTime = now + item.delay
                $0.fillMode = .backwards
                item.layer.add($0, forKey: $0.keyPath)
            }
        }
    }

    // MARK: - Compose

    private func setUpCompose() {
        composeGroup.frame = CGRect(origin: .zero, size: stageSize)
        openEnvelopeView.frame = CGRect(origin: .zero, size: stageSize)

        let body = CAShapeLayer()
        body.path = makeEnvelopeBodyPath()
        body.fillColor = UIColor.white.cgColor

        cardView.frame = CGRect(x: 28, y: 293, width: 319, height: 256)
        cardView.backgroundColor = color(0xF5F5F5)
        cardView.layer.cornerRadius = 8

        let front = CAShapeLayer()
        front.path = makeEnvelopeFrontPath()
        front.fillColor = blue.cgColor

        openEnvelopeView.layer.addSublayer(body)
        openEnvelopeView.addSubview(cardView)
        openEnvelopeView.layer.addSublayer(front)

        composeGroup.addSubview(openEnvelopeView)

        nickLabel.text = "To. 2027 \(content.nickname)"
        nickLabel.font = UIFont.pretendard(.head_sb_16).withSize(14)
        nickLabel.textColor = .hilingualBlack
        nickLabel.frame = CGRect(x: 44, y: 308, width: 287, height: 20)

        textView.backgroundColor = .clear
        textView.font = UIFont.pretendard(.body_r_15).withSize(14)
        textView.textColor = .hilingualBlack
        textView.tintColor = blue
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.delegate = self
        textView.frame = CGRect(x: 44, y: 335, width: 287, height: 175)

        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.items = [
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(dismissKeyboard))
        ]
        textView.inputAccessoryView = toolbar

        placeholderLabel.text = "Write about your 2026..."
        placeholderLabel.font = UIFont.pretendard(.body_r_15).withSize(14)
        placeholderLabel.textColor = color(0xA0A0A0)
        placeholderLabel.frame = CGRect(x: 44, y: 335, width: 287, height: 20)

        counterLabel.text = "0/\(maxLength)"
        counterLabel.font = UIFont.pretendard(.body_r_15).withSize(11)
        counterLabel.textColor = color(0xBDBDBD)
        counterLabel.textAlignment = .right
        counterLabel.frame = CGRect(x: 231, y: 518, width: 100, height: 16)

        composeGroup.addSubviews(
            nickLabel,
            textView,
            placeholderLabel,
            counterLabel
        )

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleBackgroundTap(_:)))
        tap.cancelsTouchesInView = false
        tap.delegate = self
        addGestureRecognizer(tap)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    private func makeEnvelopeBodyPath() -> CGPath {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 16, y: 646.5))
        path.addLine(to: CGPoint(x: 16, y: 273))
        path.addQuadCurve(to: CGPoint(x: 23.6, y: 262.6), controlPoint: CGPoint(x: 16, y: 265))
        path.addLine(to: CGPoint(x: 181.8, y: 211.8))
        path.addQuadCurve(to: CGPoint(x: 193.2, y: 211.8), controlPoint: CGPoint(x: 187.5, y: 210))
        path.addLine(to: CGPoint(x: 351.4, y: 262.6))
        path.addQuadCurve(to: CGPoint(x: 359, y: 273), controlPoint: CGPoint(x: 359, y: 265))
        path.addLine(to: CGPoint(x: 359, y: 646.5))
        path.addArc(withCenter: CGPoint(x: 351, y: 646.5), radius: 8, startAngle: 0, endAngle: .pi / 2, clockwise: true)
        path.addLine(to: CGPoint(x: 24, y: 654.5))
        path.addArc(withCenter: CGPoint(x: 24, y: 646.5), radius: 8, startAngle: .pi / 2, endAngle: .pi, clockwise: true)
        path.close()
        return path.cgPath
    }

    private func makeEnvelopeFrontPath() -> CGPath {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 16, y: 544.5))
        path.addLine(to: CGPoint(x: 187.5, y: 599.5))
        path.addLine(to: CGPoint(x: 359, y: 544.5))
        path.addLine(to: CGPoint(x: 359, y: 646.5))
        path.addArc(withCenter: CGPoint(x: 351, y: 646.5), radius: 8, startAngle: 0, endAngle: .pi / 2, clockwise: true)
        path.addLine(to: CGPoint(x: 24, y: 654.5))
        path.addArc(withCenter: CGPoint(x: 24, y: 646.5), radius: 8, startAngle: .pi / 2, endAngle: .pi, clockwise: true)
        path.close()
        return path.cgPath
    }

    private func makeKeyholePath() -> CGPath {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 185.999, y: 396.267))
        path.addCurve(
            to: CGPoint(x: 200.999, y: 411.267),
            controlPoint1: CGPoint(x: 194.283, y: 396.267),
            controlPoint2: CGPoint(x: 200.999, y: 402.983)
        )
        path.addCurve(
            to: CGPoint(x: 191.999, y: 425.017),
            controlPoint1: CGPoint(x: 200.999, y: 417.418),
            controlPoint2: CGPoint(x: 197.296, y: 422.702)
        )
        path.addLine(to: CGPoint(x: 191.999, y: 441.267))
        path.addLine(to: CGPoint(x: 179.999, y: 441.267))
        path.addLine(to: CGPoint(x: 179.999, y: 425.017))
        path.addCurve(
            to: CGPoint(x: 170.999, y: 411.267),
            controlPoint1: CGPoint(x: 174.702, y: 422.702),
            controlPoint2: CGPoint(x: 170.999, y: 417.418)
        )
        path.addCurve(
            to: CGPoint(x: 185.999, y: 396.267),
            controlPoint1: CGPoint(x: 170.999, y: 402.983),
            controlPoint2: CGPoint(x: 177.715, y: 396.267)
        )
        path.close()
        return path.cgPath
    }

    private func circlePath(radius: CGFloat) -> CGPath {
        UIBezierPath(
            arcCenter: CGPoint(x: 186, y: 420 + sealShiftY),
            radius: radius,
            startAngle: 0,
            endAngle: .pi * 2,
            clockwise: true
        ).cgPath
    }

    // MARK: - Seal Setup

    private func setUpSeal() {
        let full = CGRect(origin: .zero, size: stageSize)
        let zoom: CGFloat = 1.767
        let zoomOffset = CGPoint(x: -143.5004, y: -219.9228 + sealShiftY)

        shakeView.frame = full
        shakeView.isUserInteractionEnabled = false

        camView.layer.anchorPoint = .zero
        camView.frame = full

        riseView.frame = full

        mailboxArtView.frame = CGRect(
            x: 42 * zoom + zoomOffset.x,
            y: 244 * zoom + zoomOffset.y,
            width: 291 * zoom,
            height: 415 * zoom
        )

        shutterView.backgroundColor = color(0xD94313)
        shutterView.layer.anchorPoint = CGPoint(x: 0.5, y: 0)
        shutterView.frame = CGRect(x: 72.35, y: 394.93 + sealShiftY, width: 226.82, height: 42.94)

        keyholeLayer.path = makeKeyholePath()
        keyholeLayer.fillColor = color(0x212121).cgColor
        keyholeLayer.bounds = full
        keyholeLayer.anchorPoint = CGPoint(x: 186.0 / 375.0, y: 419.0 / 812.0)
        keyholeLayer.position = CGPoint(x: 186, y: 419 + sealShiftY)

        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = 36
        paragraph.maximumLineHeight = 36
        paragraph.alignment = .center

        sealedLabel.numberOfLines = 2
        sealedLabel.attributedText = NSAttributedString(
            string: "2026년 타임캡슐이\n보관되었어요",
            attributes: [
                .font: UIFont.pretendard(.head_sb_16).withSize(28),
                .foregroundColor: UIColor.white,
                .paragraphStyle: paragraph
            ]
        )
        sealedLabel.frame = CGRect(x: 0, y: 554 + sealShiftY, width: stageSize.width, height: 72)

        riseView.addSubview(mailboxArtView)
        camView.addSubview(riseView)
        shakeView.addSubviews(camView, shutterView, sealedLabel)
        shakeView.layer.addSublayer(keyholeLayer)

        envClipView.layer.anchorPoint = .zero
        envClipView.frame = full
        envClipView.clipsToBounds = true
        envClipView.isUserInteractionEnabled = false
        envClipView.layer.bounds = CGRect(x: 0, y: 0, width: 375, height: 812 - 440.87)
        envClipView.layer.opacity = 0

        envIntroView.layer.anchorPoint = .zero
        envIntroView.frame = full

        let envFrame = CGRect(x: 0, y: 0, width: 180, height: 110)

        envAView.frame = CGRect(x: 98, y: 396, width: 180, height: 110)
        envHView.frame = envFrame
        envRotateView.frame = envFrame
        envScaleView.frame = envFrame

        envArtView.frame = envFrame

        envAView.layer.transform = CATransform3DMakeTranslation(3, -4, 0)
        envRotateView.layer.transform = CATransform3DMakeRotation(-.pi / 3, 0, 0, 1)
        envScaleView.layer.transform = CATransform3DMakeScale(0.567, 0.567, 0.567)

        envScaleView.addSubview(envArtView)
        envRotateView.addSubview(envScaleView)
        envHView.addSubview(envRotateView)
        envAView.addSubview(envHView)
        envIntroView.addSubview(envAView)
        envClipView.addSubview(envIntroView)
    }

    private func setUpHeaderAndCTA() {
        headerTitleLabel.text = "2026년의 나를 기록해 주세요"
        headerTitleLabel.font = UIFont.pretendard(.head_sb_20)
        headerTitleLabel.textColor = .white
        headerTitleLabel.textAlignment = .center
        headerTitleLabel.frame = CGRect(x: 0, y: 149, width: stageSize.width, height: 28)

        burstView.frame = CGRect(origin: .zero, size: stageSize)
        burstView.isUserInteractionEnabled = false

        ringLayer.path = circlePath(radius: 62)
        ringLayer.fillColor = nil
        ringLayer.strokeColor = UIColor.white.cgColor
        ringLayer.lineWidth = 1.5
        ringLayer.opacity = 0
        burstView.layer.addSublayer(ringLayer)

        ctaButton.backgroundColor = .white
        ctaButton.layer.cornerRadius = 8
        ctaButton.titleLabel?.font = .pretendard(.body_m_16)
        ctaButton.setTitle("타임캡슐 쓰러가기", for: .normal)
        ctaButton.setTitleColor(.hilingualBlack, for: .normal)
        ctaButton.addTarget(self, action: #selector(ctaTapped), for: .touchUpInside)

        loadingIndicator.color = .hilingualBlack
        loadingIndicator.hidesWhenStopped = true
        ctaButton.addSubview(loadingIndicator)

        loadingIndicator.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
    }

    private func applySealedAppearance() {
        introGroup.alpha = 0
        composeGroup.alpha = 0
        composeGroup.isUserInteractionEnabled = false
        headerTitleLabel.alpha = 0
        shakeView.isHidden = false
        envClipView.isHidden = true
        ctaButton.isHidden = true
    }

    // MARK: - Flow

    @objc private func ctaTapped() {
        switch state {
        case .intro:
            showCompose()

        case .compose:
            requestSeal()

        case .sealing, .sealed:
            break
        }
    }

    private func showCompose() {
        state = .compose

        UIView.transition(with: ctaButton, duration: 0.2, options: .transitionCrossDissolve) {
            self.ctaButton.setTitle("타임캡슐 보관하기", for: .normal)
        }

        composeGroup.isUserInteractionEnabled = true
        updateCTAEnabled()

        UIView.animate(
            withDuration: 0.25,
            animations: {
                self.introGroup.alpha = 0
                self.composeGroup.alpha = 1
                self.headerTitleLabel.alpha = 1
            },
            completion: { _ in
                guard self.state == .compose else { return }
                self.textView.becomeFirstResponder()
            }
        )
    }

    private func requestSeal() {
        presentDialog(
            title: "타임캡슐을 보관할까요?",
            content: "저장 후에는 수정하거나 삭제할 수 없어요.\n2027년 연말결산에서 다시 만나요!",
            leftTitle: "아니요",
            rightTitle: "보관하기"
        ) { [weak self] in
            self?.beginSealing()
        }
    }

    func handleExitRequest() -> Bool {
        guard state == .compose, dialogView == nil else { return false }

        requestExit()
        return true
    }

    private func requestExit() {
        guard state == .compose, dialogView == nil else { return }

        guard !textView.text.isEmpty else {
            returnToIntro(clearingText: false)
            return
        }

        presentDialog(
            title: "지금 나가면 작성한 내용이 삭제돼요.\n정말 나가시겠어요?",
            content: "",
            leftTitle: "아니요",
            rightTitle: "나가기"
        ) { [weak self] in
            self?.returnToIntro(clearingText: true)
        }
    }

    private func returnToIntro(clearingText: Bool) {
        guard state == .compose, dialogView == nil else { return }

        state = .intro
        endEditing(true)

        if clearingText {
            textView.text = ""
            placeholderLabel.isHidden = false
            counterLabel.text = "0/\(maxLength)"
        }

        composeGroup.isUserInteractionEnabled = false
        ctaButton.isEnabled = true

        UIView.transition(with: ctaButton, duration: 0.2, options: .transitionCrossDissolve) {
            self.ctaButton.setTitle("타임캡슐 쓰러가기", for: .normal)
        }

        UIView.animate(withDuration: 0.25) {
            self.introGroup.alpha = 1
            self.composeGroup.alpha = 0
            self.headerTitleLabel.alpha = 0
            self.ctaButton.alpha = 1
        }
    }

    private func presentDialog(
        title: String,
        content: String,
        leftTitle: String,
        rightTitle: String,
        onConfirm: @escaping () -> Void
    ) {
        guard dialogView == nil else { return }

        endEditing(true)

        let dialog = Dialog()

        dialog.configure(
            style: content.isEmpty ? .titleOnly : .normal,
            title: title,
            content: content,
            leftButtonTitle: leftTitle,
            rightButtonTitle: rightTitle,
            leftAction: { [weak self, weak dialog] in
                guard let dialog else { return }
                self?.releaseDialog(dialog)
            },
            rightAction: { [weak self, weak dialog] in
                guard let dialog else { return }
                dialog.dismiss()
                self?.releaseDialog(dialog)
                onConfirm()
            }
        )

        dialog.disableOutsideTapDismiss()

        dialogView = dialog

        let host = superview ?? self
        host.addSubview(dialog)

        dialog.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        dialog.showAnimation()
    }

    private func releaseDialog(_ dialog: Dialog) {
        dialogView = nil

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dialog.removeFromSuperview()
        }
    }

    private func beginSealing() {
        let message = textView.text.trimmingCharacters(in: .whitespacesAndNewlines)

        state = .sealing
        composeGroup.isUserInteractionEnabled = false

        guard let onSealRequested else {
            failSealing()
            return
        }

        startLoading()

        onSealRequested(message) { [weak self] isSuccess in
            guard let self, self.state == .sealing else { return }

            if isSuccess {
                self.playSealing()
            } else {
                self.failSealing()
            }
        }
    }

    private func startLoading() {
        ctaButton.setTitle("", for: .normal)
        loadingIndicator.startAnimating()
    }

    private func stopLoading() {
        loadingIndicator.stopAnimating()
        ctaButton.setTitle("타임캡슐 보관하기", for: .normal)
    }

    private func failSealing() {
        stopLoading()

        state = .compose
        composeGroup.isUserInteractionEnabled = true

        let toast = ToastMessage()
        toast.configure(type: .basic, message: "보관하지 못했어요. 다시 시도해주세요.")
        addSubview(toast)

        toast.snp.makeConstraints {
            $0.bottom.equalTo(ctaButton.snp.top).offset(-8)
        }
    }

    private func playSealing() {
        loadingIndicator.stopAnimating()

        UIView.animate(
            withDuration: 0.2,
            animations: {
                self.ctaButton.alpha = 0
            },
            completion: { _ in
                self.ctaButton.isHidden = true
            }
        )

        guard !UIAccessibility.isReduceMotionEnabled else {
            applySealedAppearance()
            state = .sealed
            return
        }

        UIView.transition(with: headerTitleLabel, duration: 0.25, options: .transitionCrossDissolve) {
            self.headerTitleLabel.text = "2027년에 보내드릴게요!"
        }

        let envelopeRect = CGRect(x: 98, y: 396, width: 180, height: 110)
        let closedWidth: CGFloat = 343
        let closedHeight = closedWidth * envelopeRect.height / envelopeRect.width
        let closedRect = CGRect(x: 16, y: 654.5 - closedHeight, width: closedWidth, height: closedHeight)
        let bigScale = closedWidth / envelopeRect.width
        let bigTransform = CGAffineTransform(
            translationX: closedRect.minX - envelopeRect.minX * bigScale,
            y: closedRect.minY - envelopeRect.minY * bigScale
        ).scaledBy(x: bigScale, y: bigScale)

        let openTop: CGFloat = 211.8
        let openBottom: CGFloat = 654.5
        let squash = closedHeight / (openBottom - openTop)
        let pivotY = openBottom - composeGroup.bounds.midY
        let squashTransform = CGAffineTransform(translationX: 0, y: pivotY * (1 - squash))
            .scaledBy(x: 1, y: squash)

        envAView.layer.transform = CATransform3DIdentity
        envHView.layer.transform = CATransform3DIdentity
        envRotateView.layer.transform = CATransform3DIdentity
        envScaleView.layer.transform = CATransform3DIdentity
        envIntroView.transform = bigTransform
        envClipView.layer.bounds = CGRect(origin: .zero, size: stageSize)
        envClipView.alpha = 0
        envClipView.isHidden = false

        let texts: [UIView] = [nickLabel, textView, placeholderLabel, counterLabel]

        UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseIn) {
            texts.forEach { $0.alpha = 0 }
        }

        UIView.animate(withDuration: 0.35, delay: 0, options: .curveEaseInOut) {
            self.cardView.transform = CGAffineTransform(translationX: 0, y: 96)
        }

        UIView.animate(withDuration: 0.3, delay: 0.3, options: .curveEaseInOut) {
            self.openEnvelopeView.transform = squashTransform
            self.openEnvelopeView.alpha = 0
            self.envClipView.alpha = 1
        }

        UIView.animate(
            withDuration: 0.5,
            delay: 0.65,
            options: .curveEaseInOut,
            animations: {
                self.envIntroView.transform = .identity
            },
            completion: { [weak self] _ in
                guard let self, self.state == .sealing else { return }

                self.composeGroup.alpha = 0
                self.cardView.transform = .identity
                self.openEnvelopeView.transform = .identity
                self.openEnvelopeView.alpha = 1
                self.startSealTimeline()
            }
        )

        schedule(after: 7.05) { [weak self] in
            self?.state = .sealed
        }
    }

    private func updateCTAEnabled() {
        guard state == .compose else { return }

        let hasText = !textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        ctaButton.isEnabled = hasText
        ctaButton.alpha = hasText ? 1 : 0.4
    }

    // MARK: - Input

    func textView(
        _ textView: UITextView,
        shouldChangeTextIn range: NSRange,
        replacementText text: String
    ) -> Bool {
        guard !text.isEmpty else { return true }

        let current = textView.text ?? ""
        let removedCount = (current as NSString).substring(with: range).count
        let remaining = maxLength - (current.count - removedCount)

        guard text.count > remaining else { return true }

        UINotificationFeedbackGenerator().notificationOccurred(.error)

        if remaining > 0, let swiftRange = Range(range, in: current) {
            var updated = current
            updated.replaceSubrange(swiftRange, with: String(text.prefix(remaining)))
            textView.text = updated
            textViewDidChange(textView)
        }

        return false
    }

    func textViewDidChange(_ textView: UITextView) {
        if textView.markedTextRange == nil, textView.text.count > maxLength {
            textView.text = String(textView.text.prefix(maxLength))
        }

        placeholderLabel.isHidden = !textView.text.isEmpty
        counterLabel.text = "\(min(textView.text.count, maxLength))/\(maxLength)"

        updateCTAEnabled()
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldReceive touch: UITouch
    ) -> Bool {
        guard state == .compose, dialogView == nil, let touched = touch.view else { return false }

        return !touched.isDescendant(of: textView) && !touched.isDescendant(of: ctaButton)
    }

    @objc private func handleBackgroundTap(_ gesture: UITapGestureRecognizer) {
        let point = gesture.location(in: composeGroup)
        let envelopeRect = CGRect(x: 16, y: 210, width: 343, height: 444.5)

        endEditing(true)

        guard !envelopeRect.contains(point) else { return }

        DispatchQueue.main.async { [weak self] in
            self?.requestExit()
        }
    }

    @objc private func dismissKeyboard() {
        endEditing(true)
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard
            let window,
            let info = notification.userInfo,
            let endFrame = (info[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue,
            let duration = info[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double
        else { return }

        let curve = (info[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt) ?? 7
        let options = UIView.AnimationOptions(rawValue: curve << 16)

        let isKeyboardVisible = textView.isFirstResponder && endFrame.minY < window.bounds.height
        var shift: CGFloat = 0

        if isKeyboardVisible, state == .compose {
            let keyboardTop = convert(endFrame, from: nil).minY
            let currentShift = -composeGroup.transform.ty
            let counterBottom = convert(counterLabel.bounds, from: counterLabel).maxY + currentShift

            shift = max(0, counterBottom + 8 - keyboardTop)
        }

        UIView.animate(withDuration: duration, delay: 0, options: options) {
            self.composeGroup.transform = CGAffineTransform(translationX: 0, y: -shift)

            if self.state == .compose {
                self.headerTitleLabel.alpha = shift > 0 ? 0 : 1
            }
        }
    }

    // MARK: - Seal Timeline

    private static let shakeOffsets: [(CGFloat, CGFloat)] = [
        (0.00, 1.50), (2.39, 0.91), (2.50, 0.00), (0.85, -0.67), (-0.96, -0.82),
        (-1.64, -0.51), (-1.00, -0.01), (0.16, 0.37), (0.91, 0.45), (0.84, 0.28),
        (0.20, 0.01), (-0.41, -0.20), (-0.58, -0.25), (-0.30, -0.15), (0.11, -0.01),
        (0.34, 0.11), (0.27, 0.14), (0.03, 0.09), (-0.17, 0.00), (-0.20, -0.06),
        (-0.09, -0.07), (0.06, -0.05), (0.12, 0.00), (0.09, 0.03), (0.00, 0.04),
        (-0.07, 0.03), (-0.07, 0.00), (-0.02, -0.02), (0.03, -0.02), (0.04, -0.01),
        (0, 0)
    ]

    private static let particles: [(dx: CGFloat, dy: CGFloat, scale: CGFloat, color: UInt32, wobble: Double)] = [
        (104.7, 0.1, 3.43, 0xFFFFFF, 4.750),
        (64.9, -69.8, 4.05, 0xFFD666, 4.480),
        (-89.2, 14.1, 3.16, 0xFFAA78, 4.602),
        (62.8, 68.5, 4.26, 0xFFAA78, 4.706),
        (-54.6, 44.4, 3.15, 0xFFAA78, 4.630),
        (-95.3, -55.9, 3.94, 0xFFFFFF, 4.564),
        (-47.8, 112.5, 2.53, 0xFFFFFF, 4.653),
        (-113.2, -52.4, 2.54, 0xFFD666, 4.569),
        (84.3, -64.8, 2.79, 0xFFD666, 4.471),
        (90.8, -21.4, 5.20, 0xFFFFFF, 4.449),
        (-27.6, -118.8, 5.35, 0xFFFFFF, 4.525),
        (67.4, 104.5, 5.34, 0xFFAA78, 4.698),
        (134.9, -0.2, 3.79, 0xFFFFFF, 4.436),
        (-51.3, -40.7, 5.36, 0xFFAA78, 4.557),
        (-84.2, 101.5, 2.50, 0xFFD666, 4.640),
        (108.2, -30.7, 4.54, 0xFFD666, 4.451),
        (62.5, -73.9, 5.28, 0xFFAA78, 4.482),
        (-121.2, 54.9, 4.02, 0xFFFFFF, 4.616)
    ]

    private static let starPath: CGPath = {
        let points: [(CGFloat, CGFloat)] = [
            (0, -1), (0.28, -0.28), (1, 0), (0.28, 0.28),
            (0, 1), (-0.28, 0.28), (-1, 0), (-0.28, -0.28)
        ]

        let path = UIBezierPath()

        for (index, point) in points.enumerated() {
            let p = CGPoint(x: point.0, y: point.1)

            if index == 0 {
                path.move(to: p)
            } else {
                path.addLine(to: p)
            }
        }

        path.close()
        return path.cgPath
    }()

    private func startSealTimeline() {
        shakeView.isHidden = false
        envClipView.isHidden = false

        let origin = CACurrentMediaTime()
        let ease = CAMediaTimingFunction(name: .easeInEaseOut)
        let linear = CAMediaTimingFunction(name: .linear)
        let full = CGRect(x: 0, y: 0, width: 375, height: 812)
        let clipped = CGRect(x: 0, y: 0, width: 375, height: 812 - 440.87)
        let zoom: CGFloat = 1.767

        envIntroView.transform = .identity
        envClipView.layer.opacity = 0
        envClipView.layer.bounds = clipped
        envAView.layer.transform = CATransform3DMakeTranslation(3, -4, 0)
        envRotateView.layer.transform = CATransform3DMakeRotation(-.pi / 3, 0, 0, 1)
        envScaleView.layer.transform = CATransform3DMakeScale(0.567, 0.567, 0.567)

        func animate(
            _ layer: CALayer,
            _ keyPath: String,
            from: Any,
            at start: Double,
            duration: Double,
            _ function: CAMediaTimingFunction
        ) {
            let animation = CABasicAnimation(keyPath: keyPath)
            animation.fromValue = from
            animation.beginTime = origin + start
            animation.duration = duration
            animation.timingFunction = function
            animation.fillMode = .backwards
            layer.add(animation, forKey: keyPath)
        }

        func keyframes(
            _ layer: CALayer,
            _ keyPath: String,
            values: [Double],
            times: [Double],
            functions: [CAMediaTimingFunction],
            duration: Double
        ) {
            let animation = CAKeyframeAnimation(keyPath: keyPath)
            animation.values = values
            animation.keyTimes = times.map { NSNumber(value: $0) }
            animation.timingFunctions = functions
            animation.beginTime = origin
            animation.duration = duration
            animation.fillMode = .both
            layer.add(animation, forKey: keyPath)
        }

        animate(riseView.layer, "transform.translation.y", from: 620.0 * zoom, at: 0.7, duration: 0.85, bezier(0.33, 1.317, 0.652, 1.007))

        let camStart = CGAffineTransform(
            a: 1 / zoom,
            b: 0,
            c: 0,
            d: 1 / zoom,
            tx: 143.5004 / zoom,
            ty: (219.9228 - sealShiftY) / zoom
        )

        animate(
            camView.layer,
            "transform",
            from: NSValue(caTransform3D: CATransform3DMakeAffineTransform(camStart)),
            at: 3.25,
            duration: 0.9,
            bezier(0.333, 0, 0.667, 1)
        )

        keyframes(
            envAView.layer,
            "transform.translation.x",
            values: [0, 0, 3, 3, 3],
            times: [0, 0.4262, 0.7049, 0.8197, 1],
            functions: [linear, bezier(0.333, 0, 0.667, 1), linear, bezier(0.55, 0.055, 0.675, 0.19)],
            duration: 3.05
        )

        keyframes(
            envAView.layer,
            "transform.translation.y",
            values: [0, 0, -139, -139, -4],
            times: [0, 0.4262, 0.7049, 0.8197, 1],
            functions: [linear, bezier(0.333, 0, 0.667, 1), linear, bezier(0.55, 0.055, 0.675, 0.19)],
            duration: 3.05
        )

        keyframes(
            envHView.layer,
            "transform.translation.y",
            values: [0, 3.5, 0, -3.5, 0, 0, -34, 0, 0],
            times: [0, 0.103, 0.206, 0.309, 0.412, 0.4262, 0.5656, 0.7049, 1],
            functions: [
                ease, ease, ease, ease, linear,
                bezier(0.393, 0.008, 0.667, 1.009),
                bezier(0.333, -0.009, 0.607, 0.992),
                linear
            ],
            duration: 3.05
        )

        animate(envRotateView.layer, "transform.rotation.z", from: 0.0, at: 1.3, duration: 0.85, bezier(0.333, 0, 0.667, 1))
        animate(envScaleView.layer, "transform.scale", from: 1.0, at: 1.3, duration: 0.85, bezier(0.333, 0, 0.667, 1))

        let clip = CAKeyframeAnimation(keyPath: "bounds")
        clip.values = [NSValue(cgRect: full), NSValue(cgRect: clipped)]
        clip.keyTimes = [0, 0.672, 1]
        clip.calculationMode = .discrete
        clip.beginTime = origin
        clip.duration = 3.2
        clip.fillMode = .both
        envClipView.layer.add(clip, forKey: "bounds")

        let visibility = CAKeyframeAnimation(keyPath: "opacity")
        visibility.values = [Float(1), Float(1), Float(0)]
        visibility.keyTimes = [0, 0.999, 1]
        visibility.beginTime = origin
        visibility.duration = 3.2
        visibility.fillMode = .both
        envClipView.layer.add(visibility, forKey: "opacity")

        headerTitleLabel.layer.opacity = 0
        animate(headerTitleLabel.layer, "opacity", from: Float(1), at: 4.2, duration: 0.4, bezier(0.55, 0.055, 0.675, 0.19))

        animate(shutterView.layer, "transform.scale.y", from: 0.0, at: 4.35, duration: 0.35, bezier(0.215, 0.61, 0.355, 1))

        animate(keyholeLayer, "transform.scale", from: 0.001, at: 4.65, duration: 0.35, bezier(0.333, 1.73, 0.667, 1))
        animate(keyholeLayer, "opacity", from: Float(0), at: 4.65, duration: 0.1, bezier(0.215, 0.61, 0.355, 1))

        animate(sealedLabel.layer, "opacity", from: Float(0), at: 5.15, duration: 0.55, bezier(0.215, 0.61, 0.355, 1))
        animate(sealedLabel.layer, "transform.translation.y", from: 7.0, at: 5.15, duration: 0.55, bezier(0.215, 0.61, 0.355, 1))

        let shake = CAKeyframeAnimation(keyPath: "transform")
        shake.values = Self.shakeOffsets.map {
            NSValue(caTransform3D: CATransform3DMakeTranslation($0.0, $0.1, 0))
        }
        shake.keyTimes = (0...30).map { NSNumber(value: Double($0) / 30.0) }
        shake.beginTime = origin + 4.75
        shake.duration = 0.5
        shakeView.layer.add(shake, forKey: "shake")

        let ringGrow = CABasicAnimation(keyPath: "path")
        ringGrow.fromValue = circlePath(radius: 0.06)
        ringGrow.beginTime = origin + 4.75
        ringGrow.duration = 0.6
        ringGrow.timingFunction = bezier(0.215, 0.61, 0.355, 1)
        ringLayer.add(ringGrow, forKey: "path")

        let ringFade = CABasicAnimation(keyPath: "opacity")
        ringFade.fromValue = Float(0.8)
        ringFade.toValue = Float(0)
        ringFade.beginTime = origin + 4.75
        ringFade.duration = 0.6
        ringFade.timingFunction = linear
        ringLayer.add(ringFade, forKey: "opacity")

        burstView.layer.sublayers?
            .filter { $0 !== ringLayer }
            .forEach { $0.removeFromSuperlayer() }

        let center = CGPoint(x: 186, y: 420 + sealShiftY)

        for particle in Self.particles {
            let move = CALayer()
            move.position = center

            let scaleLayer = CALayer()
            scaleLayer.opacity = 0

            let shape = CAShapeLayer()
            shape.path = Self.starPath
            shape.fillColor = color(particle.color).cgColor

            scaleLayer.addSublayer(shape)
            move.addSublayer(scaleLayer)
            burstView.layer.addSublayer(move)

            let travel = CABasicAnimation(keyPath: "position")
            travel.fromValue = NSValue(cgPoint: center)
            travel.toValue = NSValue(cgPoint: CGPoint(x: center.x + particle.dx, y: center.y + particle.dy))
            travel.beginTime = origin + 4.75
            travel.duration = 1
            travel.timingFunction = bezier(0.215, 0.61, 0.355, 1)
            move.add(travel, forKey: "position")

            let scale = CAKeyframeAnimation(keyPath: "transform.scale")
            scale.values = [particle.scale, particle.scale, 0]
            scale.keyTimes = [0, 0.3, 1]
            scale.beginTime = origin + 4.75
            scale.duration = 1
            scaleLayer.add(scale, forKey: "scale")

            let fade = CAKeyframeAnimation(keyPath: "opacity")
            fade.values = [Float(1), Float(1), Float(0)]
            fade.keyTimes = [0, 0.5, 1]
            fade.beginTime = origin + 4.75
            fade.duration = 1
            scaleLayer.add(fade, forKey: "opacity")

            let wobble = CAKeyframeAnimation(keyPath: "transform.scale")
            wobble.values = [1.0, 1.3, 1.0, 0.7, 1.0]
            wobble.keyTimes = [0, 0.25, 0.5, 0.75, 1]
            wobble.timingFunctions = [ease, ease, ease, ease]
            wobble.beginTime = origin + 4.75
            wobble.duration = 0.314
            wobble.repeatDuration = 1.2
            wobble.timeOffset = (4.75 - particle.wobble).truncatingRemainder(dividingBy: 0.314)
            shape.add(wobble, forKey: "wobble")
        }
    }
}
