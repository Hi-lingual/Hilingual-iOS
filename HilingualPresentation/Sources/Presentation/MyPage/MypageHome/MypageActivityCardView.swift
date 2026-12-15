//
//  MypageActivityCardView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

final class MypageActivityCardView: UIControl {

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.6 : 1 }
    }

    private let title: String
    private let unit: String
    private let showsChevron: Bool

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_m_14)
        label.textColor = .gray400
        return label
    }()

    private let chevronImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(resource: .icArrowRight16Ios)
        imageView.tintColor = .gray300
        return imageView
    }()

    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.head_sb_20)
        label.textColor = .black
        return label
    }()

    private let unitLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_m_14)
        label.textColor = .gray700
        return label
    }()

    init(title: String, unit: String, showsChevron: Bool) {
        self.title = title
        self.unit = unit
        self.showsChevron = showsChevron
        super.init(frame: .zero)
        setUI()
        setLayout()
        updateValue(nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func updateValue(_ value: Int?) {
        valueLabel.text = value.map { "\($0)" } ?? "-"
    }

    private func setUI() {
        backgroundColor = .white
        layer.cornerRadius = 8
        isUserInteractionEnabled = showsChevron

        titleLabel.text = title
        unitLabel.text = unit
        chevronImageView.isHidden = !showsChevron

        addSubviews(titleLabel, chevronImageView, valueLabel, unitLabel)
    }

    private func setLayout() {
        snp.makeConstraints {
            $0.height.equalTo(80)
        }

        titleLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(12)
            $0.centerY.equalTo(snp.top).offset(20)
        }

        chevronImageView.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(12)
            $0.centerY.equalTo(titleLabel)
            $0.size.equalTo(16)
        }

        valueLabel.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(12)
            $0.centerY.equalTo(snp.top).offset(57)
        }

        unitLabel.snp.makeConstraints {
            $0.leading.equalTo(valueLabel.snp.trailing).offset(3)
            $0.firstBaseline.equalTo(valueLabel)
        }
    }
}
