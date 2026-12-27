//
//  MembershipBenefitListView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

final class MembershipBenefitListView: BaseUIView {

    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        return stackView
    }()

    override func setUI() {
        addSubview(stackView)
        setBenefits()
    }

    override func setLayout() {
        stackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    private func setBenefits() {
        let benefits: [(icon: UIImage, title: String, description: String)] = [
            (UIImage(resource: .icPen24Ios), "고쳐쓰기", "고친 문장으로 한 번 더 피드백받아요"),
            (UIImage(resource: .icGrammar24Ios), "문법, 철자 상세 피드백", "5개에서 최대 10개까지 받아요"),
            (UIImage(resource: .icAdfree24Ios), "광고 전체 제거", "앱의 모든 광고가 사라져요"),
            (UIImage(resource: .icLength24Ios), "5,000자까지 작성", "1,000자에서 5배로 늘어나요"),
            (UIImage(resource: .icReturn20Ios), "기록 살리기 3회 추가", "놓친 날에도 연속 기록을 지켜요")
        ]

        benefits.forEach { benefit in
            let rowView = MembershipBenefitRowView()
            rowView.configure(
                icon: benefit.icon,
                title: benefit.title,
                description: benefit.description
            )
            stackView.addArrangedSubview(rowView)
        }
    }
}
