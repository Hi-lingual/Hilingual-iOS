//
//  WrapUpPageThreeView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/6/26.
//

import UIKit
import SnapKit

final class WrapUpPageThreeView: BaseUIView {

    // MARK: - Type

    struct Content {
        let diaryCount: Int
        let letterCount: Int
        let longestStreak: Int
        let vocabCount: Int
        let nickname: String

        init(
            diaryCount: Int,
            letterCount: Int,
            longestStreak: Int,
            vocabCount: Int,
            nickname: String
        ) {
            self.diaryCount = diaryCount
            self.letterCount = letterCount
            self.longestStreak = longestStreak
            self.vocabCount = vocabCount
            self.nickname = nickname
        }
    }

    // MARK: - Properties

    private let content: Content
    private var hasPlayedAnimation = false

    private var isSmallSteps: Bool {
        content.diaryCount <= 9
    }

    private var statCardViews: [UIView] = []
    private var rollingNumberViews: [RollingNumberView] = []

    // MARK: - UI Components

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Your"
        label.font = .oswald(.label_sb_13)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let titleWordsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .fill
        stackView.distribution = .fill
        stackView.spacing = (" " as NSString)
            .size(withAttributes: [.font: UIFont.anton(.display_en_40)])
            .width
        return stackView
    }()

    private let firstWordLabel = WrapUpPageThreeView.makeTitleWordLabel()
    private let secondWordLabel = WrapUpPageThreeView.makeTitleWordLabel()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_m_15)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()

    private let firstRowStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 12
        stackView.distribution = .fillEqually
        return stackView
    }()

    private let secondRowStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 12
        stackView.distribution = .fillEqually
        return stackView
    }()

    private let statStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.distribution = .fillEqually
        return stackView
    }()

    // MARK: - Life Cycle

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

        guard window != nil, !hasPlayedAnimation else { return }

        hasPlayedAnimation = true
        playAnimation()
    }

    // MARK: - Setup Methods

    override func setUI() {
        backgroundColor = .clear

        configureHeader()
        configureStatCards()

        titleWordsStackView.addArrangedSubviews(
            firstWordLabel,
            secondWordLabel
        )

        addSubviews(
            titleLabel,
            titleWordsStackView,
            subtitleLabel,
            statStackView
        )
    }

    override func setLayout() {
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(10)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(16)
        }

        titleWordsStackView.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(8)
            $0.centerX.equalToSuperview()
            $0.leading.greaterThanOrEqualToSuperview().inset(16).priority(.high)
            $0.trailing.lessThanOrEqualToSuperview().inset(16).priority(.high)
            $0.height.equalTo(42)
        }

        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(titleWordsStackView.snp.bottom).offset(12)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(23)
        }

        statStackView.snp.makeConstraints {
            $0.top.equalTo(subtitleLabel.snp.bottom).offset(40)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(344)
        }
    }

    // MARK: - Configuration

    private static func makeTitleWordLabel() -> UILabel {
        let label = UILabel()
        label.font = .anton(.display_en_40)
        label.textColor = .white
        label.textAlignment = .center
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }

    private static func abbreviatedText(_ value: Int) -> String {
        max(value, 0).formatted(
            .number
                .notation(.compactName)
                .precision(.fractionLength(0...1))
                .locale(Locale(identifier: "en_US"))
        )
    }

    private func configureHeader() {
        if isSmallSteps {
            firstWordLabel.text = "Small"
            secondWordLabel.text = "Steps Counts"
            subtitleLabel.text = "\(content.nickname)의 시작을 축하합니다!"
        } else {
            firstWordLabel.text = "2026"
            secondWordLabel.text = "in Numbers"
            subtitleLabel.text = "한 해 동안 하이링구얼에 이만큼 쌓았어요!"
        }
    }

    private func configureStatCards() {
        let cards: [(String, String, String, UIColor)] = [
            ("You wrote", String(max(content.diaryCount, 0)), "Entries", .lamp),
            ("You wrote", Self.abbreviatedText(content.letterCount), "Letters", .mist),
            ("Your longest streaks", String(max(content.longestStreak, 0)), "Entries", .hilingualOrange),
            ("You've learned", Self.abbreviatedText(content.vocabCount), "Vocab", .white)
        ]

        let views = cards.map {
            makeStatCard(
                title: $0.0,
                valueText: $0.1,
                unit: $0.2,
                valueColor: $0.3
            )
        }

        statCardViews = views

        firstRowStackView.addArrangedSubviews(
            views[0],
            views[1]
        )

        secondRowStackView.addArrangedSubviews(
            views[2],
            views[3]
        )

        statStackView.addArrangedSubviews(
            firstRowStackView,
            secondRowStackView
        )
    }

    private func makeStatCard(
        title: String,
        valueText: String,
        unit: String,
        valueColor: UIColor
    ) -> UIView {
        let cardView = UIView()
        cardView.backgroundColor = .nightCard
        cardView.layer.cornerRadius = 16
        cardView.clipsToBounds = true

        let titleLabel = UILabel()
        titleLabel.font = .pretendard(.body_m_14)
        titleLabel.textColor = UIColor.dusk
        titleLabel.numberOfLines = 1
        titleLabel.text = title

        let numberView = RollingNumberView(
            text: valueText,
            font: .anton(.display_en_50),
            color: valueColor
        )

        let unitLabel = UILabel()
        unitLabel.font = .pretendard(.cap_r_12)
        unitLabel.textColor = .white
        unitLabel.textAlignment = .right
        unitLabel.text = unit

        cardView.addSubviews(
            titleLabel,
            numberView,
            unitLabel
        )

        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(12)
            $0.leading.equalToSuperview().offset(12)
            $0.trailing.equalToSuperview().inset(8)
        }

        numberView.snp.makeConstraints {
            $0.leading.greaterThanOrEqualToSuperview().offset(12).priority(.high)
            $0.trailing.equalToSuperview().inset(12)
            $0.bottom.equalTo(unitLabel.snp.top).offset(-2)
        }

        unitLabel.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(12)
            $0.bottom.equalToSuperview().inset(12)
        }

        rollingNumberViews.append(numberView)

        return cardView
    }

    // MARK: - Animation

    private func playAnimation() {
        guard !UIAccessibility.isReduceMotionEnabled else {
            showFinalState()
            return
        }

        layoutIfNeeded()
        removeAllAnimations()

        playPop(
            on: titleLabel,
            delay: 0,
            duration: 0.55,
            scales: [0.7, 1],
            opacities: [0, 1, 1],
            opacityKeyTimes: [0, 0.8, 1],
            timing: CAMediaTimingFunction(controlPoints: 0.25, 0.1, 0.25, 1)
        )

        playPop(
            on: firstWordLabel,
            delay: 0.167,
            duration: 0.333,
            scales: [0.88, 0.94, 1.02, 1.1, 1.15, 1.16, 1.12, 1.07, 1.03, 1.02, 1.0],
            opacities: [0, 0.72, 0.84, 0.91, 0.97, 1, 1, 1, 1, 1, 1]
        )

        playPop(
            on: secondWordLabel,
            delay: 0.333,
            duration: 0.5,
            scales: [0.3, 0.4, 0.56, 0.69, 0.81, 0.93, 1.02, 1.09, 1.15, 1.17, 1.13, 1.07, 1.05, 1.02, 1.01, 1.0],
            opacities: [0, 0.15, 0.35, 0.5, 0.58, 0.82, 0.85, 0.95, 1, 1, 1, 1, 1, 1, 1, 1]
        )

        let fade = CABasicAnimation(keyPath: "opacity")
        fade.fromValue = 0
        fade.toValue = 1
        fade.duration = 0.34
        subtitleLabel.layer.addDelayed(fade, delay: 0.78, forKey: "fade")

        for (index, card) in statCardViews.enumerated() {
            let cardDelay = 1.15 + Double(index) * 0.12
            let rollDelay = cardDelay + 0.2
            let numberView = rollingNumberViews[index]

            playCardIn(card, delay: cardDelay)
            numberView.play(after: rollDelay)
            numberView.playBump(after: rollDelay + numberView.lastDigitDuration - 0.05)
        }
    }

    private func playPop(
        on view: UIView,
        delay: TimeInterval,
        duration: TimeInterval,
        scales: [CGFloat],
        opacities: [CGFloat],
        opacityKeyTimes: [Double]? = nil,
        timing: CAMediaTimingFunction? = nil
    ) {
        let size = view.bounds.size
        let pivot = CGPoint(x: size.width / 2, y: size.height)

        let transform = CAKeyframeAnimation(keyPath: "transform")
        transform.values = scales.map {
            NSValue(caTransform3D: scaleTransform($0, pivot: pivot, size: size))
        }
        transform.keyTimes = evenKeyTimes(count: scales.count)
        transform.duration = duration

        let opacity = CAKeyframeAnimation(keyPath: "opacity")
        opacity.values = opacities.map { NSNumber(value: Double($0)) }
        opacity.keyTimes = opacityKeyTimes?.map { NSNumber(value: $0) }
            ?? evenKeyTimes(count: opacities.count)
        opacity.duration = duration

        if let timing {
            transform.timingFunctions = Array(repeating: timing, count: scales.count - 1)
            opacity.timingFunctions = Array(repeating: timing, count: opacities.count - 1)
        }

        view.layer.addDelayed(transform, delay: delay, forKey: "popTransform")
        view.layer.addDelayed(opacity, delay: delay, forKey: "popOpacity")
    }

    private func playCardIn(_ card: UIView, delay: TimeInterval) {
        let timing = CAMediaTimingFunction(controlPoints: 0.2, 0.7, 0.3, 1)

        let from = CGAffineTransform(translationX: 0, y: 26)
            .scaledBy(x: 0.96, y: 0.96)

        let transform = CABasicAnimation(keyPath: "transform")
        transform.fromValue = NSValue(caTransform3D: CATransform3DMakeAffineTransform(from))
        transform.toValue = NSValue(caTransform3D: CATransform3DIdentity)
        transform.duration = 0.55
        transform.timingFunction = timing

        let opacity = CABasicAnimation(keyPath: "opacity")
        opacity.fromValue = 0
        opacity.toValue = 1
        opacity.duration = 0.55
        opacity.timingFunction = timing

        card.layer.addDelayed(transform, delay: delay, forKey: "cardTransform")
        card.layer.addDelayed(opacity, delay: delay, forKey: "cardOpacity")
    }

    private func evenKeyTimes(count: Int) -> [NSNumber] {
        (0..<count).map {
            NSNumber(value: Double($0) / Double(count - 1))
        }
    }

    private func removeAllAnimations() {
        [titleLabel, firstWordLabel, secondWordLabel, subtitleLabel].forEach {
            $0.layer.removeAllAnimations()
        }

        statCardViews.forEach {
            $0.layer.removeAllAnimations()
        }

        rollingNumberViews.forEach {
            $0.showFinalState()
        }
    }

    private func showFinalState() {
        removeAllAnimations()
    }

    // MARK: - Action

    @objc private func replayAnimation() {
        playAnimation()
    }
}

// MARK: - Share Image

extension WrapUpPageThreeView {

    static let shareCanvasSize = CGSize(width: 375, height: 667)

    @MainActor
    static func makeShareImage(content: Content, scale: CGFloat = 3) -> UIImage {
        let size = shareCanvasSize
        let contentHeight: CGFloat = 495
        let verticalInset = (size.height - contentHeight) / 2

        let card = WrapUpPageThreeView(content: content)
        card.frame = CGRect(
            x: 0,
            y: 0,
            width: size.width,
            height: contentHeight
        )

        card.showFinalState()
        card.setNeedsLayout()
        card.layoutIfNeeded()

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale

        let image = UIGraphicsImageRenderer(size: size, format: format).image { renderer in
            let context = renderer.cgContext

            context.setFillColor(UIColor.nightBase.cgColor)
            context.fill(CGRect(origin: .zero, size: size))

            WrapUpSnowRenderer.drawSnow(
                in: context,
                size: size
            )

            context.saveGState()
            context.translateBy(x: 0, y: verticalInset)
            card.layer.render(in: context)
            context.restoreGState()
        }

        return image.convertedToDisplayP3()
    }
}

private extension CALayer {

    func addDelayed(
        _ animation: CAAnimation,
        delay: TimeInterval,
        forKey key: String
    ) {
        animation.beginTime = convertTime(CACurrentMediaTime(), from: nil) + delay
        animation.fillMode = .backwards
        add(animation, forKey: key)
    }
}

private func scaleTransform(
    _ scale: CGFloat,
    pivot: CGPoint,
    size: CGSize
) -> CATransform3D {
    let dx = pivot.x - size.width / 2
    let dy = pivot.y - size.height / 2

    let affine = CGAffineTransform(translationX: dx, y: dy)
        .scaledBy(x: scale, y: scale)
        .translatedBy(x: -dx, y: -dy)

    return CATransform3DMakeAffineTransform(affine)
}

private final class RollingNumberView: UIView {

    private struct Digit {
        let strip: UIView
        let steps: Int
        let duration: TimeInterval
    }

    private let digitHeight: CGFloat = 51
    private let stackView = UIStackView()
    private var digits: [Digit] = []

    var lastDigitDuration: TimeInterval {
        digits.last?.duration ?? 0.95
    }

    init(text: String, font: UIFont, color: UIColor) {
        super.init(frame: .zero)

        stackView.axis = .horizontal
        stackView.alignment = .fill
        stackView.distribution = .fill
        stackView.spacing = 0

        addSubview(stackView)
        stackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        let digitCount = text.filter { Int(String($0)) != nil }.count
        var digitIndex = 0

        for character in text {
            guard let target = Int(String(character)) else {
                stackView.addArrangedSubview(
                    makeSymbol(
                        character: character,
                        font: font,
                        color: color
                    )
                )
                continue
            }

            let loops = digitCount == 1 ? 1 : digitIndex
            let steps = loops * 10 + target
            let duration = 0.95 + 0.17 * Double(digitIndex)

            let digit = makeDigit(
                character: character,
                steps: steps,
                duration: duration,
                font: font,
                color: color
            )

            digits.append(digit)
            trimSlack(of: character, font: font)
            digitIndex += 1
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public

    func play(after delay: TimeInterval) {
        for digit in digits {
            let animation = CABasicAnimation(keyPath: "transform.translation.y")
            animation.fromValue = 0
            animation.toValue = -digitHeight * CGFloat(digit.steps)
            animation.duration = digit.duration
            animation.timingFunction = CAMediaTimingFunction(
                controlPoints: 0.2,
                0.7,
                0.2,
                1
            )

            digit.strip.layer.addDelayed(
                animation,
                delay: delay,
                forKey: "roll"
            )
        }
    }

    func playBump(after delay: TimeInterval) {
        let size = bounds.size
        let pivot = CGPoint(x: size.width, y: size.height * 0.6)
        let easeOut = CAMediaTimingFunction(name: .easeOut)

        let animation = CAKeyframeAnimation(keyPath: "transform")
        animation.values = [
            NSValue(caTransform3D: CATransform3DIdentity),
            NSValue(caTransform3D: scaleTransform(1.12, pivot: pivot, size: size)),
            NSValue(caTransform3D: CATransform3DIdentity)
        ]
        animation.keyTimes = [0, 0.4, 1]
        animation.timingFunctions = [easeOut, easeOut]
        animation.duration = 0.35

        layer.addDelayed(animation, delay: delay, forKey: "bump")
    }

    func showFinalState() {
        layer.removeAllAnimations()
        digits.forEach {
            $0.strip.layer.removeAllAnimations()
        }
    }

    // MARK: - Private

    private func trimSlack(of character: Character, font: UIFont) {
        func width(_ text: String) -> CGFloat {
            ceil((text as NSString).size(withAttributes: [.font: font]).width)
        }

        let widest = (0...9).map { width(String($0)) }.max() ?? 0
        let trim = (widest - width(String(character))) / 2

        guard trim > 0 else { return }

        let views = stackView.arrangedSubviews

        if views.count > 1 {
            let previous = views[views.count - 2]
            stackView.setCustomSpacing(
                stackView.customSpacing(after: previous) - trim,
                after: previous
            )
        }

        stackView.setCustomSpacing(-trim, after: views[views.count - 1])
    }

    private func makeSymbol(
        character: Character,
        font: UIFont,
        color: UIColor
    ) -> UILabel {
        let label = UILabel()
        label.font = font
        label.textColor = color
        label.textAlignment = .center
        label.text = String(character)
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }

    private func makeDigit(
        character: Character,
        steps: Int,
        duration: TimeInterval,
        font: UIFont,
        color: UIColor
    ) -> Digit {
        let container = UIView()
        container.clipsToBounds = true

        let placeholder = UILabel()
        placeholder.font = font
        placeholder.text = String(character)
        placeholder.textAlignment = .center
        placeholder.alpha = 0

        let strip = UIStackView()
        strip.axis = .vertical
        strip.alignment = .fill
        strip.distribution = .fillEqually

        for index in 0...steps {
            let label = UILabel()
            label.font = font
            label.textColor = color
            label.textAlignment = .center
            label.text = String(index % 10)
            strip.addArrangedSubview(label)
        }

        container.addSubview(placeholder)
        container.addSubview(strip)

        placeholder.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.height.equalTo(digitHeight)
        }

        strip.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(digitHeight * CGFloat(steps + 1))
        }

        strip.transform = CGAffineTransform(
            translationX: 0,
            y: -digitHeight * CGFloat(steps)
        )

        stackView.addArrangedSubview(container)

        return Digit(strip: strip, steps: steps, duration: duration)
    }
}
