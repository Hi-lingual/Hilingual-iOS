//
//  PaywallReviewCardView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

final class PaywallReviewCardView: BaseUIView {

    private let contentLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_r_14)
        label.textColor = .black
        label.numberOfLines = 3
        return label
    }()

    private let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.cap_r_12)
        label.textColor = .gray500
        return label
    }()

    override func setUI() {
        backgroundColor = .gray100
        layer.cornerRadius = 8
        addSubviews(contentLabel, authorLabel)
    }

    override func setLayout() {
        snp.makeConstraints {
            $0.width.equalTo(280)
            $0.height.equalTo(110)
        }

        contentLabel.snp.makeConstraints {
            $0.top.horizontalEdges.equalToSuperview().inset(12)
            $0.bottom.lessThanOrEqualTo(authorLabel.snp.top).offset(-8)
        }

        authorLabel.snp.makeConstraints {
            $0.horizontalEdges.bottom.equalToSuperview().inset(12)
        }
    }

    func configure(content: String, nickname: String, usagePeriod: String) {
        contentLabel.text = content
        authorLabel.text = "\(nickname), \(usagePeriod)"
    }
}
