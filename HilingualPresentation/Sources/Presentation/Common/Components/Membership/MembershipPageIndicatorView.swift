//
//  MembershipPageIndicatorView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

final class MembershipPageIndicatorView: BaseUIView {

    private enum Metric {
        static let dotSize: CGFloat = 6
        static let selectedWidth: CGFloat = 16
        static let spacing: CGFloat = 10
    }

    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = Metric.spacing
        return stackView
    }()

    private var barViews: [UIView] = []
    private var widthConstraints: [Constraint] = []

    override func setUI() {
        isUserInteractionEnabled = false
        addSubview(stackView)
    }

    override func setLayout() {
        stackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.height.equalTo(Metric.dotSize)
        }
    }

    func configure(numberOfPages: Int) {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        barViews.removeAll()
        widthConstraints.removeAll()

        for _ in 0..<numberOfPages {
            let slotView = UIView()
            let barView = UIView()
            barView.layer.cornerRadius = Metric.dotSize / 2

            stackView.addArrangedSubview(slotView)
            slotView.addSubview(barView)

            slotView.snp.makeConstraints {
                $0.width.equalTo(Metric.selectedWidth)
            }

            barView.snp.makeConstraints {
                $0.center.equalToSuperview()
                $0.height.equalTo(Metric.dotSize)
                widthConstraints.append($0.width.equalTo(Metric.dotSize).constraint)
            }

            barViews.append(barView)
        }

        setCurrentPage(0, animated: false)
    }

    func setCurrentPage(_ page: Int, animated: Bool) {
        guard barViews.indices.contains(page) else { return }

        for (index, barView) in barViews.enumerated() {
            let isSelected = index == page
            widthConstraints[index].update(offset: isSelected ? Metric.selectedWidth : Metric.dotSize)
            barView.backgroundColor = isSelected ? .black : .gray200
        }

        guard animated else { return }
        UIView.animate(withDuration: 0.25) {
            self.layoutIfNeeded()
        }
    }
}
