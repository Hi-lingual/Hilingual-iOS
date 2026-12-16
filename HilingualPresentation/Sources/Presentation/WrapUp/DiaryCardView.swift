//
//  DiaryCardView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/7/26.
//

import UIKit
import SnapKit

final class DiaryCardView: UIControl, UIScrollViewDelegate {

    enum Style {
        case first
        case longest

        var color: UIColor {
            switch self {
            case .first:
                return UIColor(
                    red: 72.0 / 255.0,
                    green: 122.0 / 255.0,
                    blue: 255.0 / 255.0,
                    alpha: 1
                )

            case .longest:
                return UIColor(
                    red: 255.0 / 255.0,
                    green: 105.0 / 255.0,
                    blue: 55.0 / 255.0,
                    alpha: 1
                )
            }
        }

        var title: String {
            switch self {
            case .first:
                return "Your First Diary was..."
            case .longest:
                return "Your Longest Diary was.."
            }
        }
    }

    var onTap: (() -> Void)?
    var onClose: (() -> Void)?

    private let style: Style
    private var isFullContentVisible = false
    private var hasImage = false

    private let cardContentView = UIView()
    private let headerView = UIView()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .anton(.display_en_14)
        label.textColor = .white
        return label
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(DiaryCardView.makeCloseImage(), for: .normal)
        button.alpha = 0
        button.isUserInteractionEnabled = false
        return button
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.head_sb_16)
        label.textColor = .hilingualBlack
        return label
    }()

    private let summaryLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 3
        return label
    }()

    private let stackedView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.5)
        view.layer.cornerRadius = 8
        view.alpha = 0
        view.isUserInteractionEnabled = false
        return view
    }()

    private let thumbnailView = UIImageView()
    private let fullContainerView = UIView()
    private let scrollView = UIScrollView()
    private let fullContentStackView = UIStackView()
    private let fullImageView = UIImageView()

    private let fullTextLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        return label
    }()

    private let scrollIndicatorView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(
            red: 189.0 / 255.0,
            green: 189.0 / 255.0,
            blue: 189.0 / 255.0,
            alpha: 1
        )
        view.layer.cornerRadius = 2
        view.isUserInteractionEnabled = false
        view.isHidden = true
        return view
    }()

    init(style: Style) {
        self.style = style
        super.init(frame: .zero)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private static func makeCloseImage() -> UIImage {
        let size = CGSize(width: 11.5, height: 11.5)

        return UIGraphicsImageRenderer(size: size).image { _ in
            let path = UIBezierPath()
            path.move(to: CGPoint(x: 10.75, y: 0.75))
            path.addLine(to: CGPoint(x: 0.75, y: 10.75))
            path.move(to: CGPoint(x: 0.75, y: 0.75))
            path.addLine(to: CGPoint(x: 10.75, y: 10.75))
            path.lineWidth = 1.5
            path.lineCapStyle = .round

            UIColor.white.setStroke()
            path.stroke()
        }
    }

    private static func bodyText(
        _ text: String,
        lineBreakMode: NSLineBreakMode
    ) -> NSAttributedString {
        let font = UIFont.pretendard(.body_r_15)
        let lineHeight: CGFloat = 21

        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        paragraph.lineBreakMode = lineBreakMode

        return NSAttributedString(
            string: text,
            attributes: [
                .font: font,
                .foregroundColor: UIColor.hilingualBlack,
                .paragraphStyle: paragraph,
                .kern: 0.15,
                .baselineOffset: (lineHeight - font.lineHeight) / 4
            ]
        )
    }

    private func setup() {
        backgroundColor = .clear

        layer.cornerRadius = 8
        layer.masksToBounds = false
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0
        layer.shadowRadius = 15
        layer.shadowOffset = CGSize(width: 0, height: 14)

        cardContentView.backgroundColor = .white
        cardContentView.layer.cornerRadius = 8
        cardContentView.clipsToBounds = true

        headerView.backgroundColor = style.color
        headerView.clipsToBounds = true

        titleLabel.text = style.title

        thumbnailView.backgroundColor = style.color
        thumbnailView.contentMode = .scaleAspectFill
        thumbnailView.layer.cornerRadius = 8
        thumbnailView.clipsToBounds = true

        fullImageView.contentMode = .scaleAspectFill
        fullImageView.layer.cornerRadius = 8
        fullImageView.clipsToBounds = true

        fullContainerView.isHidden = true

        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = false
        scrollView.delegate = self

        fullContentStackView.axis = .vertical
        fullContentStackView.spacing = 8

        addSubview(stackedView)
        addSubview(cardContentView)

        cardContentView.addSubviews(
            headerView,
            dateLabel,
            summaryLabel,
            thumbnailView,
            fullContainerView,
            scrollIndicatorView
        )

        headerView.addSubviews(
            titleLabel,
            closeButton
        )

        fullContainerView.addSubview(scrollView)
        scrollView.addSubview(fullContentStackView)

        fullContentStackView.addArrangedSubviews(
            fullImageView,
            fullTextLabel
        )

        closeButton.addTarget(
            self,
            action: #selector(closeTapped),
            for: .touchUpInside
        )

        addTarget(
            self,
            action: #selector(cardTapped),
            for: .touchUpInside
        )

        cardContentView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        stackedView.snp.makeConstraints {
            $0.horizontalEdges.equalToSuperview()
            $0.top.equalToSuperview().offset(10)
            $0.bottom.equalToSuperview().offset(10)
        }

        headerView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(39)
        }

        titleLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
            $0.trailing.lessThanOrEqualTo(closeButton.snp.leading)
        }

        closeButton.snp.makeConstraints {
            $0.top.trailing.equalToSuperview()
            $0.size.equalTo(CGSize(width: 42, height: 39))
        }

        dateLabel.snp.makeConstraints {
            $0.top.equalToSuperview().offset(52)
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        summaryLabel.snp.makeConstraints {
            $0.top.equalTo(dateLabel.snp.bottom).offset(12)
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        thumbnailView.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(16)
            $0.bottom.equalToSuperview().inset(16)
            $0.size.equalTo(74)
        }

        fullContainerView.snp.makeConstraints {
            $0.top.equalTo(dateLabel.snp.bottom).offset(8)
            $0.leading.equalToSuperview().offset(16)
            $0.trailing.equalToSuperview().inset(6)
            $0.bottom.equalToSuperview().inset(16)
        }

        scrollView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        fullContentStackView.snp.makeConstraints {
            $0.edges.equalTo(scrollView.contentLayoutGuide)
            $0.width.equalTo(scrollView.frameLayoutGuide).offset(-10)
        }

        fullImageView.snp.makeConstraints {
            $0.height.equalTo(172)
        }
    }

    func configure(diary: WrapUpPageFiveView.Content.Diary) {
        dateLabel.text = diary.date

        let summaryText = diary.text
            .components(separatedBy: .newlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        summaryLabel.attributedText = Self.bodyText(
            summaryText,
            lineBreakMode: .byTruncatingTail
        )

        fullTextLabel.attributedText = Self.bodyText(
            diary.text,
            lineBreakMode: .byWordWrapping
        )

        hasImage = diary.image != nil

        thumbnailView.image = diary.image
        fullImageView.image = diary.image

        thumbnailView.isHidden = !hasImage
        fullImageView.isHidden = !hasImage

        if hasImage {
            summaryLabel.snp.remakeConstraints {
                $0.centerY.equalTo(thumbnailView)
                $0.top.greaterThanOrEqualTo(dateLabel.snp.bottom).offset(12)
                $0.leading.equalToSuperview().inset(16)
                $0.trailing.equalTo(thumbnailView.snp.leading).offset(-8)
            }
        } else {
            summaryLabel.snp.remakeConstraints {
                $0.top.equalTo(dateLabel.snp.bottom).offset(12)
                $0.leading.trailing.equalToSuperview().inset(16)
            }
        }
    }

    func setCloseVisible(_ visible: Bool, animated: Bool) {
        closeButton.isUserInteractionEnabled = visible

        let changes = {
            self.closeButton.alpha = visible ? 1 : 0
        }

        guard animated else {
            changes()
            return
        }

        animateEase(duration: 0.2, changes)
    }

    func setStackedVisible(_ visible: Bool, animated: Bool) {
        let changes = {
            self.stackedView.alpha = visible ? 1 : 0
        }

        guard animated else {
            changes()
            return
        }

        animateEase(duration: 0.3, changes)
    }

    func needsExpansion(cardWidth: CGFloat) -> Bool {
        hasImage || textHeight(width: cardWidth - 32) > 21 * 3 + 0.5
    }

    func fullContentHeight(cardWidth: CGFloat) -> CGFloat {
        let imageBlock: CGFloat = hasImage ? 172 + 8 : 0
        let dateHeight = ceil(dateLabel.font.lineHeight)

        return 52 + dateHeight + 8 + imageBlock + textHeight(width: cardWidth - 32) + 16
    }

    private func textHeight(width: CGFloat) -> CGFloat {
        guard let text = fullTextLabel.attributedText else { return 0 }

        let rect = text.boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            context: nil
        )

        return ceil(rect.height)
    }

    func setShadowVisible(_ visible: Bool, duration: TimeInterval) {
        let target: Float = visible ? 0.35 : 0
        let current = layer.presentation()?.shadowOpacity ?? layer.shadowOpacity

        layer.removeAnimation(forKey: "shadowOpacity")

        guard duration > 0, !UIAccessibility.isReduceMotionEnabled else {
            layer.shadowOpacity = target
            return
        }

        let animation = CABasicAnimation(keyPath: "shadowOpacity")
        animation.fromValue = current
        animation.toValue = target
        animation.duration = duration
        animation.timingFunction = CAMediaTimingFunction(
            controlPoints: 0.25,
            0.1,
            0.25,
            1
        )

        layer.shadowOpacity = target
        layer.add(animation, forKey: "shadowOpacity")
    }

    private func animateEase(
        duration: TimeInterval,
        _ animations: @escaping () -> Void
    ) {
        guard !UIAccessibility.isReduceMotionEnabled else {
            animations()
            return
        }

        let animator = UIViewPropertyAnimator(
            duration: duration,
            controlPoint1: CGPoint(x: 0.25, y: 0.1),
            controlPoint2: CGPoint(x: 0.25, y: 1),
            animations: animations
        )

        animator.startAnimation()
    }

    func showSelectedSummary() {
        isFullContentVisible = true

        summaryLabel.isHidden = false
        thumbnailView.isHidden = !hasImage

        fullContainerView.isHidden = true
        scrollIndicatorView.isHidden = true

        setCloseVisible(true, animated: true)
    }

    func prepareFullContent() {
        isFullContentVisible = true

        summaryLabel.isHidden = true
        thumbnailView.isHidden = true

        fullImageView.isHidden = !hasImage

        fullContainerView.isHidden = false
        fullContainerView.alpha = 0
        fullContainerView.transform = CGAffineTransform(translationX: 0, y: -8)

        scrollIndicatorView.alpha = 0
        scrollView.setContentOffset(.zero, animated: false)

        setCloseVisible(true, animated: true)
    }

    func revealFullContent() {
        animateEase(duration: 0.4) {
            self.fullContainerView.alpha = 1
            self.fullContainerView.transform = .identity
            self.scrollIndicatorView.alpha = 1
        }

        setNeedsLayout()
        layoutIfNeeded()
        updateScrollIndicator()
    }

    func hideFullContent() {
        isFullContentVisible = false

        summaryLabel.isHidden = false
        thumbnailView.isHidden = !hasImage

        fullContainerView.layer.removeAllAnimations()
        fullContainerView.isHidden = true
        fullContainerView.alpha = 1
        fullContainerView.transform = .identity

        scrollIndicatorView.isHidden = true
        scrollIndicatorView.alpha = 1

        scrollView.setContentOffset(.zero, animated: false)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        updateScrollIndicator()
    }

    private func updateScrollIndicator() {
        let visibleHeight = scrollView.bounds.height
        let contentHeight = scrollView.contentSize.height

        guard
            !fullContainerView.isHidden,
            visibleHeight > 0,
            contentHeight > visibleHeight + 0.5
        else {
            scrollIndicatorView.isHidden = true
            return
        }

        let track = scrollView.convert(scrollView.bounds, to: cardContentView)
        let thumbHeight = max(24, visibleHeight * visibleHeight / contentHeight)
        let maxOffset = contentHeight - visibleHeight
        let progress = min(max(scrollView.contentOffset.y / maxOffset, 0), 1)

        scrollIndicatorView.isHidden = false
        scrollIndicatorView.frame = CGRect(
            x: cardContentView.bounds.width - 6 - 4,
            y: track.minY + (visibleHeight - thumbHeight) * progress,
            width: 4,
            height: thumbHeight
        )
    }

    @objc private func cardTapped() {
        guard !isFullContentVisible else { return }
        onTap?()
    }

    @objc private func closeTapped() {
        onClose?()
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let hit = super.hitTest(point, with: event) else { return nil }
        
        if hit.isDescendant(of: closeButton) || hit.isDescendant(of: scrollView) {
            return hit
        }
        
        return self
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()

        updateScrollIndicator()
    }
}
