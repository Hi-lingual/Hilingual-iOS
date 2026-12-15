//
//  MembershipBannerView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

final class MembershipBannerView: UIControl {

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.8 : 1 }
    }

    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(resource: .imgBannerMembershipBgIos))
        imageView.contentMode = .scaleToFill
        return imageView
    }()

    private let iconImageView = UIImageView(image: UIImage(resource: .icMembershipN20Ios))

    private let titleLabel: UILabel = {
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 3

        let label = UILabel()
        label.numberOfLines = 2
        label.attributedText = NSAttributedString(
            string: "광고 제거부터 고쳐쓰기 기능까지\n하이링구얼 멤버십으로",
            attributes: [
                .font: UIFont.pretendard(.body_sb_16),
                .foregroundColor: UIColor.white,
                .paragraphStyle: paragraphStyle
            ]
        )
        return label
    }()

    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.cap_r_12)
        label.textColor = .gray300
        return label
    }()

    private let moreLabel: UILabel = {
        let label = UILabel()
        label.text = "알아보기"
        label.font = .pretendard(.body_m_14)
        label.textColor = .white
        label.textAlignment = .center
        label.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        label.layer.cornerRadius = 4
        label.clipsToBounds = true
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUI()
        setLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(monthlyPrice: String) {
        priceLabel.text = "월 \(monthlyPrice)부터"
    }

    private func setUI() {
        backgroundColor = .black
        layer.cornerRadius = 8
        clipsToBounds = true

        addSubviews(backgroundImageView, iconImageView, titleLabel, priceLabel, moreLabel)
    }

    private func setLayout() {
        snp.makeConstraints {
            $0.height.equalTo(122)
        }

        backgroundImageView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        iconImageView.snp.makeConstraints {
            $0.top.equalToSuperview().offset(16)
            $0.leading.equalToSuperview().inset(12)
            $0.size.equalTo(20)
        }

        titleLabel.snp.makeConstraints {
            $0.top.equalTo(iconImageView.snp.bottom).offset(6)
            $0.leading.equalToSuperview().inset(12)
        }

        priceLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(8)
            $0.leading.equalToSuperview().inset(12)
        }

        moreLabel.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(12)
            $0.bottom.equalToSuperview().inset(16)
            $0.width.equalTo(80)
            $0.height.equalTo(33)
        }
    }
}
