//
//  WrapUpDiaryDetailView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/7/26.
//

import UIKit
import SnapKit
import Kingfisher

final class WrapUpDiaryDetailView: BaseUIView, UIScrollViewDelegate {

    // MARK: - Type

    struct Content {
        let headerTitle: String
        let date: String
        let imageURL: URL?
        let text: String
    }

    // MARK: - Properties

    var onClose: (() -> Void)?

    private let content: Content

    private let indicatorWidth: CGFloat = 4
    private let indicatorHeight: CGFloat = 217
    private let indicatorInset: CGFloat = 6

    // MARK: - UI Components

    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .hilingualBlue
        return view
    }()

    private let headerLabel: UILabel = {
        let label = UILabel()
        label.font = .anton(.display_en_14)
        label.textColor = .white
        label.textAlignment = .left
        return label
    }()

    private let closeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(resource: .icClose44WIos), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        return button
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.head_sb_16)
        label.textColor = .hilingualBlack
        return label
    }()

    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = false
        return scrollView
    }()

    private let contentStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 12
        return stackView
    }()

    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = .hilingualOrange
        return imageView
    }()

    private let textLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_r_15)
        label.textColor = .hilingualBlack
        label.numberOfLines = 0
        return label
    }()

    private let scrollIndicatorView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.25)
        view.layer.cornerRadius = 2
        view.alpha = 0
        view.isUserInteractionEnabled = false
        return view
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

    override func layoutSubviews() {
        super.layoutSubviews()
        updateScrollIndicator()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        guard window != nil else { return }

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.scrollViewDidScroll(self.scrollView)
        }
    }

    // MARK: - Setup Methods

    override func setUI() {
        backgroundColor = .white
        layer.cornerRadius = 8
        clipsToBounds = true

        scrollView.delegate = self

        closeButton.addTarget(
            self,
            action: #selector(closeDidTap),
            for: .touchUpInside
        )

        addSubviews(
            dateLabel,
            scrollView,
            scrollIndicatorView,
            headerView
        )

        headerView.addSubviews(
            headerLabel,
            closeButton
        )

        scrollView.addSubview(contentStackView)

        contentStackView.addArrangedSubviews(
            imageView,
            textLabel
        )

        configureContent()
    }

    override func setLayout() {
        headerView.snp.makeConstraints {
            $0.top.leading.trailing.equalToSuperview()
            $0.height.equalTo(40)
        }

        headerLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().offset(16)
            $0.centerY.equalToSuperview()
            $0.trailing.lessThanOrEqualTo(closeButton.snp.leading).offset(-8)
        }

        closeButton.snp.makeConstraints {
            $0.top.bottom.trailing.equalToSuperview()
            $0.size.equalTo(40)
        }

        dateLabel.snp.makeConstraints {
            $0.top.equalTo(headerView.snp.bottom).offset(13)
            $0.leading.trailing.equalToSuperview().inset(16)
        }

        scrollView.snp.makeConstraints {
            $0.top.equalTo(dateLabel.snp.bottom).offset(8)
            $0.leading.trailing.bottom.equalToSuperview()
        }

        contentStackView.snp.makeConstraints {
            $0.top.equalTo(scrollView.contentLayoutGuide).offset(12)
            $0.bottom.equalTo(scrollView.contentLayoutGuide).inset(16)
            $0.leading.equalTo(scrollView.contentLayoutGuide).offset(16)
            $0.trailing.equalTo(scrollView.contentLayoutGuide).inset(16)
            $0.width.equalTo(scrollView.frameLayoutGuide).offset(-32)
        }

        imageView.snp.makeConstraints {
            $0.height.equalTo(168)
        }
    }

    // MARK: - Configuration

    private func configureContent() {
        headerLabel.text = content.headerTitle
        dateLabel.text = content.date
        textLabel.text = content.text

        guard let url = content.imageURL else {
            imageView.isHidden = true
            return
        }

        imageView.kf.setImage(with: url)
    }

    // MARK: - Scroll Indicator

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        updateScrollIndicator()

        scrollIndicatorView.alpha = 1

        NSObject.cancelPreviousPerformRequests(
            withTarget: self,
            selector: #selector(fadeOutScrollIndicator),
            object: nil
        )
        perform(#selector(fadeOutScrollIndicator), with: nil, afterDelay: 0.8)
    }

    private func updateScrollIndicator() {
        let visibleHeight = scrollView.bounds.height
        let maxOffset = scrollView.contentSize.height - visibleHeight

        guard visibleHeight > 0, maxOffset > 0 else {
            scrollIndicatorView.isHidden = true
            return
        }

        let trackHeight = visibleHeight - indicatorHeight - indicatorInset * 2
        let progress = min(max(scrollView.contentOffset.y / maxOffset, 0), 1)

        scrollIndicatorView.isHidden = false
        scrollIndicatorView.frame = CGRect(
            x: bounds.width - indicatorWidth - indicatorInset,
            y: scrollView.frame.minY + indicatorInset + trackHeight * progress,
            width: indicatorWidth,
            height: indicatorHeight
        )
    }

    @objc private func fadeOutScrollIndicator() {
        UIView.animate(withDuration: 0.25) {
            self.scrollIndicatorView.alpha = 0
        }
    }

    // MARK: - Action

    @objc private func closeDidTap() {
        onClose?()
    }
}

// MARK: - Mock

extension WrapUpDiaryDetailView.Content {

    static func mock(date: String, time: String) -> Self {
        Self(
            headerTitle: "Up Late Writing... at \(time)",
            date: date,
            imageURL: URL(string: "https://picsum.photos/id/237/622/336"),
            text: """
            Today was the most stressful day in 2025 for me. It was the team building day at SOPT. I dreaded this day because I didn't know what to expect. The process was complicated and the groups were only revealed on the day itself, so setting the team in advance was impossible.

            However, after the first hour, things started to feel a lot lighter. Everyone was nervous in the same way, and that made it easier to talk. By lunch, we had already decided on a team name and a rough plan for the project.

            In the evening, I looked back at the day and realized that most of my worries were bigger in my head than in real life. I want to remember this feeling the next time I'm afraid of something new.
            """
        )
    }
}
