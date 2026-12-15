//
//  MembershipStatusCardView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

enum MembershipStatus: Equatable {
    case free
    case subscribed(plan: MembershipPlan)
}

final class MembershipStatusCardView: BaseUIView {

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "하이링구얼 멤버십"
        label.font = .pretendard(.head_sb_16)
        label.textColor = .black
        return label
    }()

    private let planLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_m_14)
        label.textColor = .gray500
        return label
    }()

    private let statusBadgeLabel: UILabel = {
        let label = UILabel()
        label.text = "이용 중"
        label.font = .pretendard(.body_m_12)
        label.textColor = .hilingualBlue
        label.textAlignment = .center
        label.backgroundColor = .hilingualBlue50
        label.layer.cornerRadius = 12
        label.clipsToBounds = true
        return label
    }()
    
    let manageButton = MembershipButton(title: "멤버십 관리")
    
    override func setUI() {
        backgroundColor = .white
        layer.cornerRadius = 8
        addSubviews(titleLabel, planLabel, statusBadgeLabel, manageButton)
    }

    override func setLayout() {
        titleLabel.snp.makeConstraints {
            $0.top.equalToSuperview().inset(16)
            $0.leading.equalToSuperview().inset(12)
        }

        planLabel.snp.makeConstraints {
            $0.top.equalTo(titleLabel.snp.bottom).offset(4)
            $0.leading.equalTo(titleLabel)
        }

        statusBadgeLabel.snp.makeConstraints {
            $0.top.equalToSuperview().inset(16)
            $0.trailing.equalToSuperview().inset(12)
            $0.width.equalTo(55)
            $0.height.equalTo(24)
        }

        manageButton.snp.makeConstraints {
            $0.top.equalTo(planLabel.snp.bottom).offset(12)
            $0.horizontalEdges.equalToSuperview().inset(12)
            $0.bottom.equalToSuperview().inset(16)
        }
    }

    func configure(plan: MembershipPlan) {
        switch plan {
        case .annual:
            planLabel.text = "연간 플랜"
        case .monthly:
            planLabel.text = "월간 플랜"
        }
    }
}
