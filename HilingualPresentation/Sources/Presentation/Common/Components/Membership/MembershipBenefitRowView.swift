//
//  MembershipBenefitRowView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

final class MembershipBenefitRowView: BaseUIView {

    private let iconContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .gray100
        view.layer.cornerRadius = 8
        return view
    }()

    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .gray700
        return imageView
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_m_14)
        label.textColor = .black
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_m_12)
        label.textColor = .gray500
        label.numberOfLines = 0
        return label
    }()

    private let textStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 2
        return stackView
    }()

    override func setUI() {
        addSubviews(iconContainerView, textStackView)
        iconContainerView.addSubview(iconImageView)
        textStackView.addArrangedSubview(titleLabel)
        textStackView.addArrangedSubview(descriptionLabel)
    }

    override func setLayout() {
        snp.makeConstraints {
            $0.height.equalTo(60)
        }

        iconContainerView.snp.makeConstraints {
            $0.leading.equalToSuperview()
            $0.centerY.equalToSuperview()
            $0.size.equalTo(36)
        }

        iconImageView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.size.equalTo(20)
        }

        textStackView.snp.makeConstraints {
            $0.leading.equalTo(iconContainerView.snp.trailing).offset(12)
            $0.trailing.equalToSuperview()
            $0.centerY.equalToSuperview()
        }
    }

    func configure(icon: UIImage, title: String, description: String) {
        iconImageView.image = icon.withRenderingMode(.alwaysTemplate)
        titleLabel.text = title
        descriptionLabel.text = description
    }
}
