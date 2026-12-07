//
//  WrapUpPageFiveView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/7/26.
//

import UIKit
import SnapKit

final class WrapUpPageFiveView: BaseUIView {

    struct Content {

        struct Diary {
            let date: String
            let text: String
            let image: UIImage?

            init(
                date: String,
                text: String,
                image: UIImage? = nil
            ) {
                self.date = date
                self.text = text
                self.image = image
            }
        }

        let firstDiary: Diary
        let longestDiary: Diary
        let hasOnlyOneDiary: Bool

        static let mock = Content(
            firstDiary: Diary(
                date: "8월 21일 목요일",
                text: "Today was the most stressful day in 2025 for me. It was the team building day at SOPT."
            ),
            longestDiary: Diary(
                date: "11월 21일 목요일",
                text: """
                Today was the most stressful day in 2025 for me. It was the team building day at SOPT. I dreaded this day because I didn't know what to expect. The process was complicated and the groups were only revealed on the day itself, so there was no way to prepare in advance.

                But once we sat down together, things started to feel different. I got to know the people around me, and the day became much more enjoyable than I had expected.

                I kept telling myself to stay calm and just take it one step at a time. In the end, everything worked out better than I could have hoped.
                """
            ),
            hasOnlyOneDiary: false
        )
    }

    private enum OpenState {
        case none
        case first
        case longest
    }

    private enum Expansion {
        case compact
        case expanded(top: CGFloat, height: CGFloat)
    }

    private enum Curve {
        case move
        case pop
        case ease

        var controlPoint1: CGPoint {
            switch self {
            case .move:
                CGPoint(x: 0.3, y: 0.8)
            case .pop:
                CGPoint(x: 0.2, y: 0.9)
            case .ease:
                CGPoint(x: 0.25, y: 0.1)
            }
        }

        var controlPoint2: CGPoint {
            switch self {
            case .move:
                CGPoint(x: 0.3, y: 1)
            case .pop:
                CGPoint(x: 0.3, y: 1.15)
            case .ease:
                CGPoint(x: 0.25, y: 1)
            }
        }
    }

    var onSelectionStateChanged: ((Bool) -> Void)?

    var isSelecting: Bool {
        openState != .none
    }

    private let content: Content
    private var openState: OpenState = .none
    private var isExpanded = false
    private var isTransitioning = false
    private var transitionToken = 0
    private var animators: [UIViewPropertyAnimator] = []

    private var isFirstOnly: Bool {
        content.hasOnlyOneDiary
    }

    private var isLongestOnly: Bool {
        !content.hasOnlyOneDiary &&
        content.firstDiary.date == content.longestDiary.date &&
        content.firstDiary.text == content.longestDiary.text
    }

    private var isSingle: Bool {
        isFirstOnly || isLongestOnly
    }

    private var idleFirstTop: CGFloat {
        isFirstOnly ? centeredTop : defaultFirstTop
    }

    private var idleLongestTop: CGFloat {
        isLongestOnly ? centeredTop : defaultLongestTop
    }

    private var idleTipTop: CGFloat {
        isSingle ? singleTipTop : defaultTipTop
    }

    private var firstTopConstraint: Constraint?
    private var longestTopConstraint: Constraint?
    private var firstHeightConstraint: Constraint?
    private var longestHeightConstraint: Constraint?

    private let cardHeight: CGFloat = 169
    private let defaultFirstTop: CGFloat = 108
    private let defaultLongestTop: CGFloat = 305
    private let defaultTipTop: CGFloat = 42
    private let singleTipTop: CGFloat = 133
    private let centeredTop: CGFloat = 199
    private let expandedTop: CGFloat = 16
    private let expandedLongHeight: CGFloat = 526
    private let fadeShift: CGFloat = 24

    private let tipView = UIView()

    private let tipTailView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 2
        view.transform = CGAffineTransform(rotationAngle: .pi / 4)
        view.isUserInteractionEnabled = false
        return view
    }()

    private let tipLabel: UILabel = {
        let label = UILabel()
        label.text = "카드를 클릭하면 그날의 일기를 읽을 수 있어요!"
        label.font = .pretendard(.body_m_15)
        label.textColor = UIColor(
            red: 10.0 / 255.0,
            green: 18.0 / 255.0,
            blue: 54.0 / 255.0,
            alpha: 1
        )
        return label
    }()

    private let firstCard = DiaryCardView(style: .first)
    private let longestCard = DiaryCardView(style: .longest)

    init(content: Content) {
        self.content = content
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        tipView.layer.shadowPath = UIBezierPath(
            roundedRect: tipView.bounds,
            cornerRadius: 19
        ).cgPath
    }

    override func setUI() {
        backgroundColor = .clear

        tipView.backgroundColor = .white
        tipView.layer.cornerRadius = 19
        tipView.layer.shadowColor = UIColor.black.cgColor
        tipView.layer.shadowOpacity = 0.25
        tipView.layer.shadowRadius = 8
        tipView.layer.shadowOffset = CGSize(width: 0, height: 6)

        addSubviews(
            tipView,
            firstCard,
            longestCard
        )

        tipView.addSubviews(
            tipTailView,
            tipLabel
        )

        firstCard.configure(diary: content.firstDiary)
        longestCard.configure(diary: content.longestDiary)

        firstCard.isHidden = isLongestOnly
        longestCard.isHidden = isFirstOnly

        firstCard.transform = tilt(-2)
        longestCard.transform = tilt(2)

        firstCard.onTap = { [weak self] in
            self?.open(.first)
        }

        longestCard.onTap = { [weak self] in
            self?.open(.longest)
        }

        firstCard.onClose = { [weak self] in
            self?.close()
        }

        longestCard.onClose = { [weak self] in
            self?.close()
        }
    }

    override func setLayout() {
        tipView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(idleTipTop)
            $0.centerX.equalToSuperview()
            $0.height.equalTo(38)
            $0.leading.greaterThanOrEqualToSuperview().offset(8)
            $0.trailing.lessThanOrEqualToSuperview().offset(-8)
        }

        tipLabel.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        tipTailView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(31)
            $0.centerX.equalToSuperview()
            $0.size.equalTo(12)
        }

        firstCard.snp.makeConstraints {
            firstTopConstraint = $0.top
                .equalToSuperview()
                .offset(idleFirstTop)
                .constraint

            $0.leading.trailing.equalToSuperview().inset(16)

            firstHeightConstraint = $0.height
                .equalTo(cardHeight)
                .constraint
        }

        longestCard.snp.makeConstraints {
            longestTopConstraint = $0.top
                .equalToSuperview()
                .offset(idleLongestTop)
                .constraint

            $0.leading.trailing.equalToSuperview().inset(16)

            longestHeightConstraint = $0.height
                .equalTo(cardHeight)
                .constraint
        }
    }

    // MARK: - Helpers

    private func tilt(_ degrees: CGFloat, scale: CGFloat = 1) -> CGAffineTransform {
        CGAffineTransform(rotationAngle: degrees * .pi / 180)
            .scaledBy(x: scale, y: scale)
    }

    private func idleTilt(of card: DiaryCardView) -> CGFloat {
        card === firstCard ? -2 : 2
    }

    private func idleTop(of card: DiaryCardView) -> CGFloat {
        card === firstCard ? idleFirstTop : idleLongestTop
    }

    private func topConstraint(of card: DiaryCardView) -> Constraint? {
        card === firstCard ? firstTopConstraint : longestTopConstraint
    }

    private func heightConstraint(of card: DiaryCardView) -> Constraint? {
        card === firstCard ? firstHeightConstraint : longestHeightConstraint
    }

    private func expansion(for card: DiaryCardView) -> Expansion {
        let cardWidth = bounds.width - 32

        guard card.needsExpansion(cardWidth: cardWidth) else {
            return .compact
        }

        let maxHeight = min(
            expandedLongHeight,
            max(cardHeight, bounds.height - expandedTop - 16)
        )
        let fullHeight = card.fullContentHeight(cardWidth: cardWidth)
        let height = min(max(fullHeight, cardHeight), maxHeight)

        guard fullHeight < maxHeight else {
            return .expanded(top: expandedTop, height: maxHeight)
        }

        let centered = centeredTop + (cardHeight - height) / 2

        return .expanded(top: max(expandedTop, centered), height: height)
    }

    private func schedule(after delay: TimeInterval, _ block: @escaping () -> Void) {
        guard delay > 0, !UIAccessibility.isReduceMotionEnabled else {
            block()
            return
        }

        let token = transitionToken

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self, token == self.transitionToken else { return }
            block()
        }
    }

    private func run(
        duration: TimeInterval,
        curve: Curve,
        delay: TimeInterval = 0,
        _ animations: @escaping () -> Void
    ) {
        schedule(after: delay) { [weak self] in
            guard let self else { return }

            guard !UIAccessibility.isReduceMotionEnabled else {
                animations()
                self.layoutIfNeeded()
                return
            }

            let animator = UIViewPropertyAnimator(
                duration: duration,
                controlPoint1: curve.controlPoint1,
                controlPoint2: curve.controlPoint2
            ) {
                animations()
                self.layoutIfNeeded()
            }

            animator.addCompletion { [weak self, weak animator] _ in
                guard let self, let animator else { return }
                self.animators.removeAll { $0 === animator }
            }

            self.animators.append(animator)
            animator.startAnimation()
        }
    }

    private func finishTransition(
        after delay: TimeInterval,
        _ completion: (() -> Void)? = nil
    ) {
        schedule(after: delay) { [weak self] in
            self?.isTransitioning = false
            completion?()
        }
    }

    private func cancelTransitions() {
        transitionToken += 1
        isTransitioning = false

        let running = animators
        animators.removeAll()

        running.forEach {
            if $0.state == .active {
                $0.stopAnimation(false)
            }

            if $0.state == .stopped {
                $0.finishAnimation(at: .current)
            }
        }

        tipView.layer.removeAllAnimations()
    }

    private func setTipVisible(_ visible: Bool) {
        run(
            duration: visible ? 0.25 : 0.15,
            curve: .ease,
            delay: visible ? 0.35 : 0
        ) {
            self.tipView.alpha = visible ? 1 : 0
            self.tipView.transform = visible
                ? .identity
                : CGAffineTransform(translationX: 0, y: -6)
        }
    }

    // MARK: - Open / Close

    private func open(_ state: OpenState) {
        guard case .none = openState, state != .none, !isTransitioning else { return }

        let selected = state == .first ? firstCard : longestCard
        let other = state == .first ? longestCard : firstCard

        openState = state
        isTransitioning = true
        transitionToken += 1

        onSelectionStateChanged?(true)

        superview?.layoutIfNeeded()
        layoutIfNeeded()

        setTipVisible(false)

        other.isUserInteractionEnabled = false
        bringSubviewToFront(selected)

        fadeOut(other, shift: state == .first ? fadeShift : -fadeShift)

        switch expansion(for: selected) {
        case .compact:
            isExpanded = false
            openCompact(selected)

        case .expanded(let top, let height):
            isExpanded = true
            openExpanded(selected, top: top, height: height)
        }
    }

    private func fadeOut(_ card: DiaryCardView, shift: CGFloat) {
        run(duration: 0.2, curve: .ease) {
            card.alpha = 0
        }

        run(duration: 0.3, curve: .ease) {
            self.topConstraint(of: card)?.update(
                offset: self.idleTop(of: card) + shift
            )
            card.transform = self.tilt(self.idleTilt(of: card), scale: 0.96)
        }
    }

    private func openCompact(_ card: DiaryCardView) {
        card.showSelectedSummary()
        card.setShadowVisible(true, duration: 0.3)
        card.setStackedVisible(true, animated: true)

        run(duration: 0.45, curve: .pop) {
            self.topConstraint(of: card)?.update(offset: self.centeredTop)
            card.transform = .identity
        }

        finishTransition(after: 0.45)
    }

    private func openExpanded(
        _ card: DiaryCardView,
        top: CGFloat,
        height: CGFloat
    ) {
        card.prepareFullContent()
        card.setShadowVisible(true, duration: 0)

        run(duration: 0.35, curve: .move) {
            self.topConstraint(of: card)?.update(offset: top)
            card.transform = .identity
        }

        run(duration: 0.5, curve: .move, delay: 0.3) {
            self.heightConstraint(of: card)?.update(offset: height)
        }

        schedule(after: 0.3) {
            card.revealFullContent()
        }

        finishTransition(after: 0.8)
    }

    private func close() {
        guard openState != .none, !isTransitioning else { return }

        let selected = openState == .first ? firstCard : longestCard
        let other = openState == .first ? longestCard : firstCard
        let wasExpanded = isExpanded

        isTransitioning = true
        transitionToken += 1

        bringSubviewToFront(longestCard)

        [firstCard, longestCard].forEach {
            $0.setCloseVisible(false, animated: true)
            $0.setShadowVisible(false, duration: 0.3)
            $0.hideFullContent()
        }

        selected.setStackedVisible(false, animated: true)

        if wasExpanded {
            run(duration: 0.3, curve: .move) {
                self.heightConstraint(of: selected)?.update(offset: self.cardHeight)
            }
        }

        let selectedDelay: TimeInterval = (selected === longestCard || wasExpanded) ? 0.2 : 0
        let otherDelay: TimeInterval = other === longestCard ? 0.2 : 0

        returnToIdle(selected, delay: selectedDelay, restoresAlpha: false)
        returnToIdle(other, delay: otherDelay, restoresAlpha: true)

        setTipVisible(true)

        finishTransition(after: max(selectedDelay, otherDelay) + 0.4) { [weak self] in
            guard let self else { return }

            self.openState = .none
            self.isExpanded = false

            self.firstCard.isUserInteractionEnabled = true
            self.longestCard.isUserInteractionEnabled = true

            self.onSelectionStateChanged?(false)
        }
    }

    private func returnToIdle(
        _ card: DiaryCardView,
        delay: TimeInterval,
        restoresAlpha: Bool
    ) {
        run(duration: 0.4, curve: .move, delay: delay) {
            self.topConstraint(of: card)?.update(offset: self.idleTop(of: card))
            card.transform = self.tilt(self.idleTilt(of: card))
        }

        guard restoresAlpha else { return }

        run(duration: 0.3, curve: .ease, delay: delay) {
            card.alpha = 1
        }
    }

    func closeSelection() {
        close()
    }

    // MARK: - Reset

    func resetSelectionForPageTransition() {
        guard openState != .none || isTransitioning else { return }

        cancelTransitions()
        applyIdleState()

        openState = .none
        isExpanded = false

        onSelectionStateChanged?(false)

        layoutIfNeeded()
    }

    private func applyIdleState() {
        [firstCard, longestCard].forEach { card in
            card.hideFullContent()
            card.setCloseVisible(false, animated: false)
            card.setShadowVisible(false, duration: 0)
            card.setStackedVisible(false, animated: false)

            card.alpha = 1
            card.transform = tilt(idleTilt(of: card))
            card.isUserInteractionEnabled = true

            topConstraint(of: card)?.update(offset: idleTop(of: card))
            heightConstraint(of: card)?.update(offset: cardHeight)
        }

        bringSubviewToFront(longestCard)

        tipView.alpha = 1
        tipView.transform = .identity
    }

    var shareGroupCenterY: CGFloat {
        isSingle
            ? centeredTop + cardHeight / 2
            : (defaultFirstTop + defaultLongestTop + cardHeight) / 2
    }

    func prepareForShareLayout() {
        applyIdleState()

        tipView.isHidden = true

        layoutIfNeeded()
    }

    func resetForShareImage() {
        cancelTransitions()
        openState = .none
        isExpanded = false
        prepareForShareLayout()
    }
}

extension WrapUpPageFiveView {

    static let shareCanvasSize = CGSize(
        width: 375,
        height: 667
    )

    @MainActor
    static func makeShareImage(
        content: Content,
        scale: CGFloat = 3
    ) -> UIImage {
        let size = shareCanvasSize
        let contentHeight: CGFloat = 500

        let view = WrapUpPageFiveView(content: content)

        view.frame = CGRect(
            x: 0,
            y: 0,
            width: size.width,
            height: contentHeight
        )

        view.setNeedsLayout()
        view.layoutIfNeeded()
        view.prepareForShareLayout()

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale

        return UIGraphicsImageRenderer(
            size: size,
            format: format
        ).image { renderer in

            let context = renderer.cgContext

            context.setFillColor(UIColor.nightBase.cgColor)
            context.fill(CGRect(origin: .zero, size: size))

            WrapUpSnowRenderer.drawSnow(
                in: context,
                size: size
            )

            context.saveGState()

            context.translateBy(
                x: 0,
                y: size.height / 2 - view.shareGroupCenterY
            )

            view.layer.render(in: context)

            context.restoreGState()
        }
    }
}
