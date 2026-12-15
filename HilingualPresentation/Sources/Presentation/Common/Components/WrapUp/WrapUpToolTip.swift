//
//  WrapUpToolTip.swift
//  HilingualPresentation
//
//  Created by youngseo on 11/28/26.
//

import UIKit
import SnapKit

// MARK: - Type

enum WrapUpToolTipType {
    case text
    case icon
}

final class WrapUpToolTip: UIView {

    // MARK: - UI Components

    private let tooltip: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 19
        return view
    }()

    private let tooltipLabel: UILabel = {
        let label = UILabel()
        label.attributedText = .pretendard(
            .wrapup_body_m_15,
            text: "카드를 클릭하면 그날의 일기를 읽을 수 있어요!"
        )
        label.textColor = .nightBase
        label.textAlignment = .center
        return label
    }()

    private let iconView: UIImageView = {
        let imageView = UIImageView(
            image: UIImage(named: "ic_star", in: .module, compatibleWith: nil)?
                .withRenderingMode(.alwaysTemplate)
        )
        imageView.tintColor = .nightBase
        imageView.contentMode = .scaleAspectFit
        imageView.isHidden = true
        return imageView
    }()

    private let contentStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 6
        return stackView
    }()

    private let tailView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 2
        view.transform = CGAffineTransform(rotationAngle: .pi / 4)
        return view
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
        tooltip.layer.shadowColor = UIColor.black.cgColor
        tooltip.layer.shadowOpacity = 0.25
        tooltip.layer.shadowRadius = 8
        tooltip.layer.shadowOffset = CGSize(width: 0, height: 6)
    }

    private func setUI() {
        addSubviews(tooltip, tailView)

        tooltip.addSubview(contentStackView)
        contentStackView.addArrangedSubviews(iconView, tooltipLabel)
    }

    private func setLayout() {
        tooltip.snp.makeConstraints {
            $0.top.horizontalEdges.equalToSuperview()
            $0.height.equalTo(38)
        }

        contentStackView.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.horizontalEdges.equalToSuperview().inset(16)
        }

        iconView.snp.makeConstraints {
            $0.width.equalTo(0)
            $0.height.equalTo(14)
        }

        tailView.snp.makeConstraints {
            $0.size.equalTo(12)
            $0.centerX.equalToSuperview().offset(4)
            $0.centerY.equalTo(tooltip.snp.bottom).offset(-1)
        }

        snp.makeConstraints {
            $0.bottom.equalTo(tooltip.snp.bottom).offset(7.49)
        }
    }

    // MARK: - Public Methods

    func configure(text: String, type: WrapUpToolTipType = .text) {
        tooltipLabel.attributedText = .pretendard(.wrapup_body_m_15, text: text)

        switch type {
        case .text:
            iconView.snp.updateConstraints {
                $0.width.equalTo(0)
            }
            iconView.isHidden = true

        case .icon:
            iconView.isHidden = false
            iconView.snp.updateConstraints {
                $0.width.equalTo(14)
            }
        }
    }
}
