//
//  MembershipStatusCardView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

enum MembershipStatus {
    case free
    case subscribed
}

final class MembershipStatusCardView: BaseUIView {

    override func setUI() {
        backgroundColor = .white
        layer.cornerRadius = 8
    }

    override func setLayout() {}
}
