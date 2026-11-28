//
//  WrapUpBanner.swift
//  HilingualPresentation
//
//  Created by youngseo on 11/28/26.
//

import UIKit
import SnapKit

final class WrapUpBanner: UIControl {

    // MARK: - UI Components

    private let illustrationImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .imgWrapupBannerIllustration)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let groundImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .imgWrapupBannerGround)
        imageView.contentMode = .scaleToFill
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "2026 ENGLISH DIARY WRAP UP"
        label.font = .anton(.display_en_18)
        label.textColor = .white
        return label
    }()

    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "나의 WRAP UP 확인하기"
        label.font = .pretendard(.body_m_12)
        label.textColor = .mist
        return label
    }()

    private let arrowImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .icArrowRight16Ios)
            .withRenderingMode(.alwaysTemplate)
        imageView.tintColor = .mist
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let subtitleStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 0
        return stackView
    }()

    private let textStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .leading
        stackView.spacing = 0
        stackView.isUserInteractionEnabled = false
        return stackView
    }()

    // MARK: - Lifecycle

    override init(frame: CGRect) {
        super.init(frame: frame)
        setStyle()
        setUI()
        setLayout()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup Methods

    private func setStyle() {
        backgroundColor = .nightBase
        layer.cornerRadius = 8
        clipsToBounds = true

        isAccessibilityElement = true
        accessibilityTraits = .button
        accessibilityLabel = "나의 WRAP UP 확인하기"
    }

    private func setUI() {
        addSubviews(
            illustrationImageView,
            groundImageView,
            textStackView
        )

        textStackView.addArrangedSubviews(titleLabel, subtitleStackView)
        subtitleStackView.addArrangedSubviews(subtitleLabel, arrowImageView)
    }

    private func setLayout() {
        snp.makeConstraints {
            $0.height.equalTo(72)
        }

        illustrationImageView.snp.makeConstraints {
            $0.trailing.bottom.equalToSuperview()
            $0.size.equalTo(CGSize(width: 343, height: 72))
        }

        groundImageView.snp.makeConstraints {
            $0.bottom.horizontalEdges.equalToSuperview()
            $0.height.equalTo(9)
        }

        textStackView.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.leading.equalToSuperview().offset(12)
        }

        arrowImageView.snp.makeConstraints {
            $0.size.equalTo(16)
        }
    }
}
