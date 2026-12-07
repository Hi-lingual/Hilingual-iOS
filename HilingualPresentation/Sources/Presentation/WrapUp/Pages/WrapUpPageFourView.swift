//
//  WrapUpPageFourView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/6/26.
//

import UIKit
import SnapKit
import Kingfisher

final class WrapUpPageFourView: BaseUIView {

    struct Content {

        enum WritingType {
            case earlyBird
            case daydreamer
            case goldenHour
            case nightOwl

            var title: String {
                switch self {
                case .earlyBird:
                    return "Early Bird"
                case .daydreamer:
                    return "Daydreamer"
                case .goldenHour:
                    return "Golden Hour"
                case .nightOwl:
                    return "Night Owl"
                }
            }

            var subtitle: String {
                switch self {
                case .earlyBird:
                    return "하루를 시작하며 영어로 생각을 정리했어요."
                case .daydreamer:
                    return "바쁜 하루 틈틈이 기록을 남겼어요."
                case .goldenHour:
                    return "하루를 마무리하며 오늘을 돌아봤어요."
                case .nightOwl:
                    return "깊은 밤, 가장 솔직한 이야기를 썼어요."
                }
            }

            var icon: UIImage {
                switch self {
                case .earlyBird:
                    return UIImage(resource: .icTimeEarlyBird20Ios)
                case .daydreamer:
                    return UIImage(resource: .icTimeDayDreamer20Ios)
                case .goldenHour:
                    return UIImage(resource: .icTimeGoldenHour20Ios)
                case .nightOwl:
                    return UIImage(resource: .icTimeNightOwl20Ios)
                }
            }

            var gradientColors: [UIColor] {
                switch self {
                case .earlyBird:
                    [.color(.earlyBirdStart), .color(.earlyBirdEnd)]
                case .daydreamer:
                    [.color(.daydreamerStart), .color(.daydreamerEnd)]
                case .goldenHour:
                    [.color(.goldenHourStart), .color(.goldenHourEnd)]
                case .nightOwl:
                    [.color(.nightSky0), .color(.nightSky100)]
                }
            }

            var article: String {
                switch self {
                case .earlyBird:
                    return "an"
                case .daydreamer, .goldenHour, .nightOwl:
                    return "a"
                }
            }
        }

        let writingType: WritingType
        let averageHour: Int
        let averageMinute: Int
        let latestDiaryDate: String
        let latestDiaryTime: String
        let latestDiaryText: String

        init(
            writingType: WritingType,
            averageHour: Int,
            averageMinute: Int,
            latestDiaryDate: String,
            latestDiaryTime: String,
            latestDiaryText: String
        ) {
            self.writingType = writingType
            self.averageHour = averageHour
            self.averageMinute = averageMinute
            self.latestDiaryDate = latestDiaryDate
            self.latestDiaryTime = latestDiaryTime
            self.latestDiaryText = latestDiaryText
        }
    }

    var onLatestDiaryTap: (() -> Void)?

    private let content: Content
    private var clockRays: [UIView] = []
    private var latestDiaryTextTrailingToCardConstraint: Constraint?
    private var latestDiaryTextTrailingToImageConstraint: Constraint?

    private let youLabel: UILabel = {
        let label = UILabel()
        label.font = .oswald(.label_sb_13)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let typeLabel: UILabel = {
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

    private let clockContainerView = UIView()

    private let clockIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let clockDescriptionLabel: UILabel = {
        let label = UILabel()
        label.text = "평균 작성 시간"
        label.font = .pretendard(.cap_r_12)
        label.textColor = .gray200
        label.textAlignment = .center
        return label
    }()

    private let clockHourLabels: [UILabel] = ["0", "6", "12", "18"].map {
        let label = UILabel()
        label.text = $0
        label.font = .pretendard(.body_m_12)
        label.textColor = .gray200
        label.textAlignment = .center
        return label
    }

    private let hourFlipView = FlipDigitView()
    private let minuteFlipView = FlipDigitView()

    private let colonLabel: UILabel = {
        let label = UILabel()
        label.text = ":"
        label.font = .anton(.display_en_40)
        label.textColor = .white
        label.textAlignment = .center
        return label
    }()

    private let latestDiaryCardView: UIControl = {
        let view = UIControl()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        view.clipsToBounds = true
        return view
    }()

    private let latestDiaryHeaderView: UIView = {
        let view = UIView()
        view.backgroundColor = .hilingualBlue
        return view
    }()

    private let latestDiaryHeaderLabel: UILabel = {
        let label = UILabel()
        label.font = .anton(.display_en_14)
        label.textColor = .white
        label.textAlignment = .left
        return label
    }()

    private let latestDiaryDateLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.head_sb_16)
        label.textColor = .hilingualBlack
        return label
    }()

    private let latestDiaryTextLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_r_15)
        label.textColor = .hilingualBlack
        label.numberOfLines = 2
        return label
    }()

    private let latestDiaryImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.isHidden = true
        return imageView
    }()

    init(content: Content) {
        self.content = content
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setUI() {
        backgroundColor = .clear
        configureClock()

        addSubviews(
            youLabel,
            typeLabel,
            subtitleLabel,
            clockContainerView,
            latestDiaryCardView
        )

        clockContainerView.addSubviews(
            clockIconImageView,
            clockDescriptionLabel,
            hourFlipView,
            minuteFlipView,
            colonLabel
        )

        clockHourLabels.forEach {
            clockContainerView.addSubview($0)
        }

        latestDiaryCardView.addSubviews(
            latestDiaryHeaderView,
            latestDiaryDateLabel,
            latestDiaryTextLabel,
            latestDiaryImageView
        )

        latestDiaryHeaderView.addSubview(latestDiaryHeaderLabel)

        latestDiaryHeaderView.isUserInteractionEnabled = false
        latestDiaryCardView.addTarget(
            self,
            action: #selector(latestDiaryDidTap),
            for: .touchUpInside
        )

        configureContent()
    }

    override func setLayout() {
        youLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(10)
            $0.centerX.equalToSuperview()
        }

        typeLabel.snp.makeConstraints {
            $0.top.equalTo(youLabel.snp.bottom).offset(8)
            $0.centerX.equalToSuperview()
            $0.horizontalEdges.equalToSuperview().inset(24)
            $0.height.equalTo(52)
        }

        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(typeLabel.snp.bottom).offset(12)
            $0.centerX.equalToSuperview()
            $0.horizontalEdges.equalToSuperview().inset(20)
        }

        clockContainerView.snp.makeConstraints {
            $0.top.equalTo(subtitleLabel.snp.bottom).offset(12)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(290)
        }

        clockHourLabels[0].snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.top.equalToSuperview().offset(2)
            $0.size.equalTo(CGSize(width: 24, height: 20))
        }

        clockHourLabels[1].snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.trailing.equalToSuperview().offset(-2)
            $0.size.equalTo(CGSize(width: 24, height: 20))
        }

        clockHourLabels[2].snp.makeConstraints {
            $0.centerX.equalToSuperview()
            $0.bottom.equalToSuperview().offset(-2)
            $0.size.equalTo(CGSize(width: 28, height: 20))
        }

        clockHourLabels[3].snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.leading.equalToSuperview().offset(2)
            $0.size.equalTo(CGSize(width: 24, height: 20))
        }

        clockIconImageView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(75)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(20)
        }

        clockDescriptionLabel.snp.makeConstraints {
            $0.top.equalTo(clockIconImageView.snp.bottom).offset(4)
            $0.centerX.equalToSuperview()
        }

        hourFlipView.snp.makeConstraints {
            $0.top.equalTo(clockDescriptionLabel.snp.bottom).offset(8)
            $0.trailing.equalTo(clockContainerView.snp.centerX).offset(-8)
            $0.size.equalTo(CGSize(width: 56, height: 66))
        }

        minuteFlipView.snp.makeConstraints {
            $0.centerY.equalTo(hourFlipView)
            $0.leading.equalTo(clockContainerView.snp.centerX).offset(8)
            $0.size.equalTo(CGSize(width: 56, height: 66))
        }

        colonLabel.snp.makeConstraints {
            $0.centerX.equalTo(clockContainerView)
            $0.centerY.equalTo(hourFlipView)
            $0.width.equalTo(12)
        }

        latestDiaryCardView.snp.makeConstraints {
            $0.top.equalTo(clockHourLabels[2].snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
            $0.height.equalTo(136)
        }

        latestDiaryHeaderView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(40)
        }

        latestDiaryHeaderLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
            $0.trailing.lessThanOrEqualToSuperview().inset(8)
        }

        latestDiaryDateLabel.snp.makeConstraints {
            $0.top.equalTo(latestDiaryHeaderView.snp.bottom).offset(16)
            $0.leading.equalToSuperview().offset(12)
            $0.trailing.equalToSuperview().inset(12)
        }

        latestDiaryTextLabel.snp.makeConstraints {
            $0.top.equalTo(latestDiaryDateLabel.snp.bottom).offset(4)
            $0.leading.equalToSuperview().inset(12)
            $0.bottom.lessThanOrEqualToSuperview().inset(16)

            latestDiaryTextTrailingToCardConstraint = $0.trailing
                .equalToSuperview()
                .inset(12)
                .constraint

            latestDiaryTextTrailingToImageConstraint = $0.trailing
                .equalTo(latestDiaryImageView.snp.leading)
                .offset(-4)
                .constraint
        }

        latestDiaryImageView.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(17)
            $0.centerY.equalToSuperview().offset(10)
            $0.size.equalTo(CGSize(width: 64, height: 64))
        }

        latestDiaryTextTrailingToImageConstraint?.deactivate()
    }

    private func configureClock() {
        clockContainerView.isUserInteractionEnabled = false

        clockRays = (0..<24).map { index in
            let ray = UIView()
            ray.backgroundColor = .white

            let isMainRay = index % 4 == 0
            let isMediumRay = index % 2 == 0
            let width: CGFloat = isMainRay ? 8 : (isMediumRay ? 6 : 4)
            let height: CGFloat = isMainRay ? 28 : (isMediumRay ? 18 : 12)

            ray.layer.cornerRadius = width / 2
            clockContainerView.addSubview(ray)

            ray.snp.makeConstraints {
                $0.center.equalToSuperview()
                $0.size.equalTo(CGSize(width: width, height: height))
            }

            let angle = CGFloat(index) * 15 * .pi / 180
            ray.transform = CGAffineTransform(rotationAngle: angle)
                .translatedBy(x: 0, y: -105)

            return ray
        }
    }

    private func configureContent() {
        youLabel.text = "You are \(content.writingType.article)"
        typeLabel.text = content.writingType.title
        subtitleLabel.text = content.writingType.subtitle
        clockIconImageView.image = content.writingType.icon

        hourFlipView.setDigit(String(format: "%02d", content.averageHour))
        minuteFlipView.setDigit(String(format: "%02d", content.averageMinute))

        latestDiaryHeaderLabel.text =
            "Up Late Writing... at \(content.latestDiaryTime)"

        latestDiaryDateLabel.text = content.latestDiaryDate
        latestDiaryTextLabel.text = content.latestDiaryText

        configureLatestDiaryImage(with: nil)
    }

    @objc private func latestDiaryDidTap() {
        onLatestDiaryTap?()
    }

    func playIntroAnimation() {
        layer.removeAllAnimations()

        youLabel.alpha = 0
        youLabel.transform = CGAffineTransform(scaleX: 0.7, y: 0.7)

        typeLabel.alpha = 0
        typeLabel.transform = CGAffineTransform(scaleX: 0.88, y: 0.88)

        subtitleLabel.alpha = 0

        hourFlipView.prepareForFlip()
        minuteFlipView.prepareForFlip()

        colonLabel.alpha = 1

        latestDiaryCardView.alpha = 0
        latestDiaryCardView.transform = CGAffineTransform(translationX: 0, y: 70)

        UIView.animate(
            withDuration: 0.55,
            delay: 0,
            options: [.curveEaseOut]
        ) {
            self.youLabel.alpha = 1
            self.youLabel.transform = .identity
        }

        UIView.animate(
            withDuration: 0.45,
            delay: 0.167,
            options: [.curveEaseOut]
        ) {
            self.typeLabel.alpha = 1
            self.typeLabel.transform = CGAffineTransform(scaleX: 1.12, y: 1.12)
        } completion: { _ in
            UIView.animate(withDuration: 0.2) {
                self.typeLabel.transform = .identity
            }
        }

        UIView.animate(
            withDuration: 0.34,
            delay: 0.78,
            options: [.curveLinear]
        ) {
            self.subtitleLabel.alpha = 1
        }

        hourFlipView.playFlip(after: 1.3)
        minuteFlipView.playFlip(after: 1.58)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in
            self?.startColonBlinkAnimation()
        }

        UIView.animate(
            withDuration: 0.6,
            delay: 2.65,
            options: [.curveEaseOut]
        ) {
            self.latestDiaryCardView.alpha = 1
            self.latestDiaryCardView.transform = .identity
        }
    }

    func showFinalState() {
        youLabel.alpha = 1
        youLabel.transform = .identity

        typeLabel.alpha = 1
        typeLabel.transform = .identity

        subtitleLabel.alpha = 1

        hourFlipView.showFinalState()
        minuteFlipView.showFinalState()

        colonLabel.alpha = 1
        colonLabel.layer.removeAnimation(forKey: "colonBlink")

        latestDiaryCardView.alpha = 1
        latestDiaryCardView.transform = .identity
    }

    private func startColonBlinkAnimation() {
        colonLabel.layer.removeAnimation(forKey: "colonBlink")

        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = 1
        animation.toValue = 0.2
        animation.duration = 0.5
        animation.autoreverses = true
        animation.repeatCount = .infinity

        colonLabel.layer.add(animation, forKey: "colonBlink")
    }

    private func configureLatestDiaryImage(with url: URL?) {
        guard let url else {
            latestDiaryImageView.kf.cancelDownloadTask()
            latestDiaryImageView.image = nil
            latestDiaryImageView.isHidden = true

            latestDiaryTextTrailingToImageConstraint?.deactivate()
            latestDiaryTextTrailingToCardConstraint?.activate()

            return
        }

        latestDiaryImageView.kf.setImage(with: url) { [weak self] result in
            guard let self else { return }

            switch result {
            case .success:
                self.latestDiaryImageView.isHidden = false
                self.latestDiaryTextTrailingToCardConstraint?.deactivate()
                self.latestDiaryTextTrailingToImageConstraint?.activate()

            case .failure:
                self.configureLatestDiaryImage(with: nil)
            }
        }
    }
}

private final class HalfDigitView: UIView {

    enum Position { case top, bottom }

    private let position: Position
    private let label = UILabel()
    private let shadeView = UIView()

    var text: String? {
        get { label.text }
        set { label.text = newValue }
    }

    init(position: Position) {
        self.position = position
        super.init(frame: .zero)

        backgroundColor = .white
        clipsToBounds = true

        label.font = .anton(.display_en_40)
        label.textColor = .hilingualOrange
        label.textAlignment = .center
        label.numberOfLines = 1
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.7
        label.baselineAdjustment = .alignCenters
        addSubview(label)

        shadeView.backgroundColor = UIColor.black.withAlphaComponent(0.08)
        shadeView.isHidden = (position == .bottom)
        addSubview(shadeView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let height = bounds.height

        label.frame = CGRect(
            x: 0,
            y: position == .top ? 0 : -height,
            width: bounds.width,
            height: height * 2
        )
        shadeView.frame = bounds
    }
}

private final class FlipDigitView: UIView {

    private let cardView = UIView()

    private let topHalf = HalfDigitView(position: .top)
    private let bottomHalf = HalfDigitView(position: .bottom)

    private let oldTopFlap = HalfDigitView(position: .top)
    private let newBottomFlap = HalfDigitView(position: .bottom)

    private let middleShadowView = UIView()
    private let middleLineView = UIView()

    private var displayedDigit: String?
    private var nextDigit: String = ""
    private var flipToken = 0

    private let cornerRadius: CGFloat = 8.76
    private let collapsed = CGAffineTransform(scaleX: 1, y: 0.001)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        layer.shadowPath = UIBezierPath(
            roundedRect: bounds,
            cornerRadius: cornerRadius
        ).cgPath

        let width = bounds.width
        let half = bounds.height / 2

        topHalf.frame = CGRect(x: 0, y: 0, width: width, height: half)
        bottomHalf.frame = CGRect(x: 0, y: half, width: width, height: half)

        oldTopFlap.bounds = CGRect(x: 0, y: 0, width: width, height: half)
        oldTopFlap.layer.anchorPoint = CGPoint(x: 0.5, y: 1)
        oldTopFlap.layer.position = CGPoint(x: width / 2, y: half)

        newBottomFlap.bounds = CGRect(x: 0, y: 0, width: width, height: half)
        newBottomFlap.layer.anchorPoint = CGPoint(x: 0.5, y: 0)
        newBottomFlap.layer.position = CGPoint(x: width / 2, y: half)
    }

    // MARK: - Public

    func setDigit(_ value: String) {
        nextDigit = value
        renderFinal()
    }

    func prepareForFlip() {
        cancelFlip()
        layoutIfNeeded()

        displayedDigit = nil

        topHalf.text = nextDigit
        bottomHalf.text = ""

        oldTopFlap.text = ""
        oldTopFlap.transform = .identity
        oldTopFlap.isHidden = false

        newBottomFlap.text = nextDigit
        newBottomFlap.transform = collapsed
        newBottomFlap.isHidden = true
    }

    func playFlip(after delay: TimeInterval) {
        prepareForFlip()
        let token = flipToken

        UIView.animate(
            withDuration: 0.17,
            delay: delay,
            options: [.curveEaseIn]
        ) {
            self.oldTopFlap.transform = self.collapsed
        } completion: { [weak self] finished in
            guard let self, finished, token == self.flipToken else { return }

            self.oldTopFlap.isHidden = true
            self.newBottomFlap.transform = self.collapsed
            self.newBottomFlap.isHidden = false

            UIView.animate(
                withDuration: 0.19,
                delay: 0,
                options: [.curveEaseOut]
            ) {
                self.newBottomFlap.transform = .identity
            } completion: { [weak self] finished in
                guard let self, finished, token == self.flipToken else { return }
                self.renderFinal()
            }
        }
    }

    func showFinalState() {
        cancelFlip()
        renderFinal()
    }

    // MARK: - Private

    private func cancelFlip() {
        flipToken += 1
        oldTopFlap.layer.removeAllAnimations()
        newBottomFlap.layer.removeAllAnimations()
    }

    private func renderFinal() {
        displayedDigit = nextDigit

        topHalf.text = nextDigit
        bottomHalf.text = nextDigit

        oldTopFlap.transform = .identity
        oldTopFlap.isHidden = true

        newBottomFlap.transform = .identity
        newBottomFlap.isHidden = true
    }

    private func setup() {
        backgroundColor = .clear
        clipsToBounds = false

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.16
        layer.shadowRadius = 5
        layer.shadowOffset = CGSize(width: 0, height: 3)

        addSubview(cardView)
        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = cornerRadius
        cardView.clipsToBounds = true
        cardView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        cardView.addSubviews(bottomHalf, topHalf, newBottomFlap, oldTopFlap)

        oldTopFlap.isHidden = true
        newBottomFlap.isHidden = true

        cardView.addSubview(middleShadowView)
        middleShadowView.backgroundColor = UIColor.black.withAlphaComponent(0.06)
        middleShadowView.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview()
            $0.centerY.equalToSuperview()
            $0.height.equalTo(2)
        }

        cardView.addSubview(middleLineView)
        middleLineView.backgroundColor = UIColor.black.withAlphaComponent(0.12)
        middleLineView.snp.makeConstraints {
            $0.leading.trailing.equalToSuperview()
            $0.centerY.equalToSuperview()
            $0.height.equalTo(1)
        }
    }
}

extension WrapUpPageFourView {

    static let shareCanvasSize = CGSize(width: 375, height: 667)

    @MainActor
    static func makeShareImage(
        content: Content,
        scale: CGFloat = 3
    ) -> UIImage {

        let size = shareCanvasSize
        let contentHeight: CGFloat = 560
        let verticalInset = (size.height - contentHeight) / 2

        let view = WrapUpPageFourView(content: content)

        view.frame = CGRect(
            x: 0,
            y: 0,
            width: size.width,
            height: contentHeight
        )

        view.setNeedsLayout()
        view.layoutIfNeeded()
        view.showFinalState()

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale

        return UIGraphicsImageRenderer(
            size: size,
            format: format
        ).image { renderer in
            let context = renderer.cgContext

            WrapUpSnowRenderer.drawGradient(
                in: context,
                size: size,
                colors: content.writingType.gradientColors
            )

            WrapUpSnowRenderer.drawSnow(
                in: context,
                size: size
            )

            context.saveGState()
            context.translateBy(x: 0, y: verticalInset)
            view.layer.render(in: context)
            context.restoreGState()
        }
    }
}
