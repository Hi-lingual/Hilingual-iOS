//
//  PaywallCarouselView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

final class PaywallCarouselView: BaseUIView {

    private struct Item {
        let image: UIImage
        let description: String
        let highlight: String
    }

    private enum Metric {
        static let horizontalInset: CGFloat = 16
        static let imageRatio: CGFloat = 288 / 475
        static let autoScrollSeconds: UInt64 = 3
    }

    private let items: [Item] = [
        Item(
            image: UIImage(resource: .imgPaywallRewriteIos),
            description: "멤버십이면 고쳐쓰기로 한 번 더 피드백 받아요",
            highlight: "고쳐쓰기"
        ),
        Item(
            image: UIImage(resource: .imgPaywallFeedbackIos),
            description: "멤버십이면 피드백을 최대 10개까지 받아요",
            highlight: "피드백을 최대 10개"
        ),
        Item(
            image: UIImage(resource: .imgPaywallAdfreeIos),
            description: "멤버십이면 광고 없이 일기를 쓸 수 있어요",
            highlight: "광고 없이"
        ),
        Item(
            image: UIImage(resource: .imgPaywallLengthIos),
            description: "멤버십이면 일기를 5,000자까지 쓸 수 있어요",
            highlight: "5,000자"
        ),
        Item(
            image: UIImage(resource: .imgPaywallStreakIos),
            description: "멤버십이면 기록 살리기를 3번 더 쓸 수 있어요",
            highlight: "기록 살리기"
        )
    ]

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        return label
    }()

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isPagingEnabled = true
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .never
        return collectionView
    }()

    private let pageIndicatorView = MembershipPageIndicatorView()

    private var currentPage = 0
    private var laidOutSize: CGSize = .zero
    private var autoScrollTask: Task<Void, Never>?

    override func setUI() {
        addSubviews(descriptionLabel, collectionView, pageIndicatorView)

        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(
            PaywallCarouselCell.self,
            forCellWithReuseIdentifier: PaywallCarouselCell.reuseIdentifier
        )

        pageIndicatorView.configure(numberOfPages: items.count)
        updateDescription()
    }

    override func setLayout() {
        descriptionLabel.snp.makeConstraints {
            $0.top.equalToSuperview()
            $0.horizontalEdges.equalToSuperview().inset(Metric.horizontalInset)
        }

        collectionView.snp.makeConstraints {
            $0.top.equalTo(descriptionLabel.snp.bottom).offset(16)
            $0.horizontalEdges.equalToSuperview()
            $0.height.equalTo(snp.width)
                .multipliedBy(Metric.imageRatio)
                .offset(-Metric.horizontalInset * 2 * Metric.imageRatio)
        }

        pageIndicatorView.snp.makeConstraints {
            $0.top.equalTo(collectionView.snp.bottom).offset(23)
            $0.centerX.equalToSuperview()
            $0.bottom.equalToSuperview()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()

        let size = collectionView.bounds.size
        guard size.width > 0, size.height > 0, size != laidOutSize else { return }
        laidOutSize = size

        let page = currentPage
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.itemSize = size
            layout.invalidateLayout()
        }
        collectionView.layoutIfNeeded()
        collectionView.contentOffset = CGPoint(x: size.width * CGFloat(page + 1), y: 0)
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        if window == nil {
            stopAutoScroll()
        } else {
            normalizeOffset()
            startAutoScroll()
        }
    }

    private func startAutoScroll() {
        stopAutoScroll()

        autoScrollTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: Metric.autoScrollSeconds * 1_000_000_000)
                guard !Task.isCancelled, let self else { return }
                self.scrollToNextPage()
            }
        }
    }

    private func stopAutoScroll() {
        autoScrollTask?.cancel()
        autoScrollTask = nil
    }

    private func scrollToNextPage() {
        let width = collectionView.bounds.width
        guard width > 0, !UIAccessibility.isVoiceOverRunning else { return }

        normalizeOffset()
        collectionView.setContentOffset(
            CGPoint(x: width * CGFloat(currentPage + 2), y: 0),
            animated: true
        )
    }

    private func normalizeOffset() {
        let width = collectionView.bounds.width
        guard width > 0, laidOutSize.width > 0 else { return }

        collectionView.contentOffset = CGPoint(x: width * CGFloat(currentPage + 1), y: 0)
    }

    private func itemIndex(for index: Int) -> Int {
        (index - 1 + items.count) % items.count
    }

    private func updateDescription() {
        let item = items[currentPage]
        let attributedText = NSMutableAttributedString(
            string: item.description,
            attributes: [
                .font: UIFont.pretendard(.body_m_15),
                .foregroundColor: UIColor.gray500
            ]
        )
        attributedText.addAttributes(
            [
                .font: UIFont.pretendard(.body_m_15),
                .foregroundColor: UIColor.black
            ],
            range: (item.description as NSString).range(of: item.highlight)
        )
        descriptionLabel.attributedText = attributedText
    }
}

extension PaywallCarouselView: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        items.count + 2
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: PaywallCarouselCell.reuseIdentifier,
            for: indexPath
        ) as? PaywallCarouselCell else {
            return UICollectionViewCell()
        }

        let item = items[itemIndex(for: indexPath.item)]
        cell.configure(image: item.image)
        return cell
    }
}

extension PaywallCarouselView: UICollectionViewDelegate {

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let width = scrollView.bounds.width
        guard width > 0, width == laidOutSize.width else { return }

        let index = Int((scrollView.contentOffset.x / width).rounded())
        guard (0...items.count + 1).contains(index) else { return }

        let page = itemIndex(for: index)
        guard page != currentPage else { return }

        currentPage = page
        pageIndicatorView.setCurrentPage(page, animated: true)
        updateDescription()
    }

    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        normalizeOffset()
    }

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        stopAutoScroll()
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        guard !decelerate else { return }
        normalizeOffset()
        startAutoScroll()
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        normalizeOffset()
        startAutoScroll()
    }
}

private final class PaywallCarouselCell: UICollectionViewCell {

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)

        contentView.addSubview(imageView)
        imageView.snp.makeConstraints {
            $0.verticalEdges.equalToSuperview()
            $0.horizontalEdges.equalToSuperview().inset(16)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(image: UIImage) {
        imageView.image = image
    }
}
