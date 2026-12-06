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
    private var valueLabels: [UILabel] = []

    // MARK: - UI Components

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Your"
        label.font = .oswald(.label_sb_13)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let mainTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .anton(.display_en_40)
        label.textColor = .white
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        return label
    }()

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

        addSubviews(
            titleLabel,
            mainTitleLabel,
            subtitleLabel,
            statStackView
        )

        setInitialAnimationState()
    }

    override func setLayout() {
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(10)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(16)
        }

        mainTitleLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(8)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(42)
        }

        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(mainTitleLabel.snp.bottom).offset(12)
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

    private func configureHeader() {
        if isSmallSteps {
            mainTitleLabel.text = "Small Steps Count"
            subtitleLabel.text = "\(content.nickname)의 시작을 축하합니다!"
        } else {
            mainTitleLabel.text = "2026 in Numbers"
            subtitleLabel.text = "한 해 동안 하이링구얼에 이만큼 쌓았어요!"
        }
    }

    private func configureStatCards() {
        let cards: [(String, Int, String, UIColor)] = [
            ("You wrote", content.diaryCount, "Entries", .lamp),
            ("You wrote", content.letterCount, "Letters", .mist),
            ("Your longest streaks", content.longestStreak, "Entries", .hilingualOrange),
            ("You've learned", content.vocabCount, "Vocab", .white)
        ]

        let views = cards.map {
            makeStatCard(
                title: $0.0,
                value: $0.1,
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
        value: Int,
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

        let valueLabel = UILabel()
        valueLabel.font = .anton(.display_en_50)
        valueLabel.textColor = valueColor
        valueLabel.textAlignment = .right
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.5
        valueLabel.text = "\(value)"

        let unitLabel = UILabel()
        unitLabel.font = .pretendard(.cap_r_12)
        unitLabel.textColor = .white
        unitLabel.textAlignment = .right
        unitLabel.text = unit

        cardView.addSubviews(
            titleLabel,
            valueLabel,
            unitLabel
        )

        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(12)
            $0.leading.equalToSuperview().offset(12)
            $0.trailing.equalToSuperview().inset(8)
        }

        valueLabel.snp.makeConstraints {
            $0.leading.greaterThanOrEqualToSuperview().offset(12)
            $0.trailing.equalToSuperview().inset(12)
            $0.bottom.equalTo(unitLabel.snp.top).offset(-2)
            $0.height.equalTo(51)
        }

        unitLabel.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(12)
            $0.bottom.equalToSuperview().inset(12)
        }

        valueLabels.append(valueLabel)

        return cardView
    }

    // MARK: - Animation

    private func setInitialAnimationState() {
        titleLabel.alpha = 0
        titleLabel.transform = CGAffineTransform(scaleX: 0.7, y: 0.7)

        mainTitleLabel.alpha = 0
        mainTitleLabel.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)

        subtitleLabel.alpha = 0
        subtitleLabel.transform = CGAffineTransform(translationX: 0, y: 10)

        statCardViews.forEach {
            $0.alpha = 0
            $0.transform = CGAffineTransform(
                translationX: 0,
                y: 26
            ).scaledBy(x: 0.96, y: 0.96)
        }
    }

    private func playAnimation() {
        guard !UIAccessibility.isReduceMotionEnabled else {
            showFinalState()
            return
        }

        setInitialAnimationState()

        UIView.animate(
            withDuration: 0.55,
            delay: 0,
            options: .curveEaseOut
        ) {
            self.titleLabel.alpha = 1
            self.titleLabel.transform = .identity
        }

        UIView.animate(
            withDuration: 0.45,
            delay: 0.167,
            usingSpringWithDamping: 0.65,
            initialSpringVelocity: 0.5
        ) {
            self.mainTitleLabel.alpha = 1
            self.mainTitleLabel.transform = .identity
        }

        UIView.animate(
            withDuration: 0.34,
            delay: 0.78,
            options: .curveLinear
        ) {
            self.subtitleLabel.alpha = 1
            self.subtitleLabel.transform = .identity
        }

        for (index, card) in statCardViews.enumerated() {
            let delay = 1.15 + (Double(index) * 0.12)

            UIView.animate(
                withDuration: 0.55,
                delay: delay,
                usingSpringWithDamping: 0.8,
                initialSpringVelocity: 0.4
            ) {
                card.alpha = 1
                card.transform = .identity
            }

            playValueAnimation(
                valueLabels[index],
                delay: delay + 1.1
            )
        }
    }

    private func playValueAnimation(
        _ label: UILabel,
        delay: TimeInterval
    ) {
        label.alpha = 0
        label.transform = CGAffineTransform(
            translationX: 0,
            y: 18
        )

        UIView.animate(
            withDuration: 0.45,
            delay: delay,
            options: .curveEaseOut
        ) {
            label.alpha = 1
            label.transform = .identity
        } completion: { _ in
            UIView.animate(
                withDuration: 0.35,
                delay: 0,
                usingSpringWithDamping: 0.55,
                initialSpringVelocity: 0.5
            ) {
                label.transform = CGAffineTransform(
                    scaleX: 1.12,
                    y: 1.12
                )
            } completion: { _ in
                UIView.animate(withDuration: 0.2) {
                    label.transform = .identity
                }
            }
        }
    }

    private func showFinalState() {
        titleLabel.alpha = 1
        titleLabel.transform = .identity

        mainTitleLabel.alpha = 1
        mainTitleLabel.transform = .identity

        subtitleLabel.alpha = 1
        subtitleLabel.transform = .identity

        statCardViews.forEach {
            $0.alpha = 1
            $0.transform = .identity
        }

        valueLabels.forEach {
            $0.alpha = 1
            $0.transform = .identity
        }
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
    static func makeShareImage(
        content: Content,
        scale: CGFloat = 3
    ) -> UIImage {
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

        return UIGraphicsImageRenderer(
            size: size,
            format: format
        ).image { renderer in
            let context = renderer.cgContext

            context.setFillColor(UIColor.nightBase.cgColor)
            context.fill(CGRect(origin: .zero, size: size))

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

            context.saveGState()
            context.translateBy(x: 0, y: verticalInset)
            card.layer.render(in: context)
            context.restoreGState()
        }
    }

    private static func random(_ seed: Int) -> CGFloat {
        let value = sin(Double(seed) * 12.9898) * 43758.5453
        return CGFloat(value - floor(value))
    }
}
