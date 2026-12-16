//
//  MembershipManageButton.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

final class MembershipButton: UIButton {

    init(title: String) {
        super.init(frame: .zero)
        setUI(title: title)
        setLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setUI(title: String) {
        setTitle(title, for: .normal)
        setTitleColor(.white, for: .normal)
        titleLabel?.font = .pretendard(.body_m_14)
        backgroundColor = .hilingualBlack
        layer.cornerRadius = 4
    }

    private func setLayout() {
        snp.makeConstraints {
            $0.height.equalTo(37)
        }
    }
}
