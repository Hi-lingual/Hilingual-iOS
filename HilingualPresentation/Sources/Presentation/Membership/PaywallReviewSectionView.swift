//
//  PaywallReviewSectionView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

struct PaywallReview {
    let content: String
    let nickname: String
    let usagePeriod: String
}

final class PaywallReviewSectionView: BaseUIView {

    private enum Metric {
        static let horizontalInset: CGFloat = 16
        static let cardSpacing: CGFloat = 8
        static let starCount = 5
        static let autoScrollSeconds: UInt64 = 3
    }

    private let ratingContainerView = UIView()

    private let leftLaurelImageView = UIImageView(image: UIImage(resource: .imgLaurelLeftIos))
    private let rightLaurelImageView = UIImageView(image: UIImage(resource: .imgLaurelRightIos))

    private let starStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 2
        return stackView
    }()

    private let ratingLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.head_sb_20)
        label.textColor = .black
        label.textAlignment = .center
        return label
    }()

    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.decelerationRate = .fast
        scrollView.contentInsetAdjustmentBehavior = .never
        return scrollView
    }()

    private let cardStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = Metric.cardSpacing
        return stackView
    }()

    private var currentIndex = 0
    private var autoScrollTask: Task<Void, Never>?

    override func setUI() {
        addSubviews(ratingContainerView, scrollView)
        ratingContainerView.addSubviews(
            leftLaurelImageView,
            starStackView,
            ratingLabel,
            rightLaurelImageView
        )
        scrollView.addSubview(cardStackView)
        scrollView.delegate = self

        for _ in 0..<Metric.starCount {
            starStackView.addArrangedSubview(UIImageView(image: UIImage(resource: .icStar16Ios)))
        }
    }

    override func setLayout() {
        ratingContainerView.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.centerX.equalToSuperview()
        }

        leftLaurelImageView.snp.makeConstraints {
            $0.leading.verticalEdges.equalToSuperview()
        }
        
        starStackView.snp.makeConstraints {
            $0.centerX.equalTo(ratingLabel)
            $0.bottom.equalTo(ratingLabel.snp.top).offset(-10)
        }
        
        ratingLabel.snp.makeConstraints {
            $0.leading.equalTo(leftLaurelImageView.snp.trailing).offset(16)
            $0.trailing.equalTo(rightLaurelImageView.snp.leading).offset(-16)
            $0.centerY.equalToSuperview().offset(13)
        }
        
        rightLaurelImageView.snp.makeConstraints {
            $0.trailing.verticalEdges.equalToSuperview()
        }

        scrollView.snp.makeConstraints {
            $0.top.equalTo(ratingContainerView.snp.bottom).offset(20)
            $0.horizontalEdges.bottom.equalToSuperview()
        }

        cardStackView.snp.makeConstraints {
            $0.verticalEdges.equalToSuperview()
            $0.horizontalEdges.equalToSuperview().inset(Metric.horizontalInset)
            $0.height.equalToSuperview()
        }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        if window == nil {
            stopAutoScroll()
        } else {
            startAutoScroll()
        }
    }

    func configure(rating: String, reviews: [PaywallReview]) {
        ratingLabel.text = "5점 만점에 \(rating)점"

        cardStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        reviews.forEach { review in
            let cardView = PaywallReviewCardView()
            cardView.configure(
                content: review.content,
                nickname: review.nickname,
                usagePeriod: review.usagePeriod
            )
            cardStackView.addArrangedSubview(cardView)
        }

        currentIndex = 0
        scrollView.contentOffset = .zero
    }

    private func startAutoScroll() {
        stopAutoScroll()

        autoScrollTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: Metric.autoScrollSeconds * 1_000_000_000)
                guard !Task.isCancelled, let self else { return }
                self.scrollToNextCard()
            }
        }
    }

    private func stopAutoScroll() {
        autoScrollTask?.cancel()
        autoScrollTask = nil
    }

    private func scrollToNextCard() {
        let cardCount = cardStackView.arrangedSubviews.count
        guard cardCount > 1, !UIAccessibility.isVoiceOverRunning else { return }

        currentIndex = (currentIndex + 1) % cardCount
        scrollView.setContentOffset(
            CGPoint(x: offsetX(for: currentIndex), y: 0),
            animated: true
        )
    }

    private func offsetX(for index: Int) -> CGFloat {
        let cardViews = cardStackView.arrangedSubviews
        guard cardViews.indices.contains(index) else { return 0 }

        let maxOffsetX = max(0, scrollView.contentSize.width - scrollView.bounds.width)
        return min(cardViews[index].frame.minX, maxOffsetX)
    }
}

extension PaywallReviewSectionView: UIScrollViewDelegate {

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        stopAutoScroll()
    }

    func scrollViewWillEndDragging(
        _ scrollView: UIScrollView,
        withVelocity velocity: CGPoint,
        targetContentOffset: UnsafeMutablePointer<CGPoint>
    ) {
        let indices = cardStackView.arrangedSubviews.indices
        guard let lastIndex = indices.last else { return }

        if velocity.x > 0.2 {
            currentIndex = min(currentIndex + 1, lastIndex)
        } else if velocity.x < -0.2 {
            currentIndex = max(currentIndex - 1, 0)
        } else {
            let currentX = scrollView.contentOffset.x
            currentIndex = indices.min {
                abs(offsetX(for: $0) - currentX) < abs(offsetX(for: $1) - currentX)
            } ?? currentIndex
        }

        targetContentOffset.pointee.x = offsetX(for: currentIndex)
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        startAutoScroll()
    }
}
