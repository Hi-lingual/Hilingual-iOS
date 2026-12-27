//
//  MembershipPageIndicatorView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/15/26.
//

import UIKit
import SnapKit

final class MembershipPageIndicatorView: BaseUIView {

    private let canvasView = PageIndicatorCanvasView()
    private var widthConstraint: Constraint?

    override func setUI() {
        isUserInteractionEnabled = false
        addSubview(canvasView)
    }

    override func setLayout() {
        snp.makeConstraints {
            $0.height.equalTo(6)
            widthConstraint = $0.width.equalTo(0).constraint
        }

        canvasView.snp.makeConstraints {
            $0.edges.equalToSuperview().inset(-PageIndicatorCanvasView.padding)
        }
    }

    func configure(numberOfPages: Int) {
        canvasView.numberOfPages = numberOfPages
        widthConstraint?.update(offset: canvasView.contentWidth)
        setCurrentPage(0, animated: false)
    }

    func setCurrentPage(_ page: Int, animated: Bool) {
        guard (0..<canvasView.numberOfPages).contains(page) else { return }

        guard animated else {
            canvasView.currentPage = page
            return
        }

        UIView.transition(
            with: canvasView,
            duration: 0.25,
            options: [.transitionCrossDissolve, .beginFromCurrentState]
        ) {
            self.canvasView.currentPage = page
        }
    }
}

private final class PageIndicatorCanvasView: UIView {

    static let padding: CGFloat = 4

    private let dotSize: CGFloat = 6
    private let selectedWidth: CGFloat = 16
    private let spacing: CGFloat = 10

    var numberOfPages = 0 {
        didSet { setNeedsDisplay() }
    }

    var currentPage = 0 {
        didSet { setNeedsDisplay() }
    }

    var contentWidth: CGFloat {
        guard numberOfPages > 0 else { return 0 }
        return CGFloat(numberOfPages) * selectedWidth + CGFloat(numberOfPages - 1) * spacing
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        for index in 0..<numberOfPages {
            let isSelected = index == currentPage
            let width = isSelected ? selectedWidth : dotSize
            let slotX = Self.padding + CGFloat(index) * (selectedWidth + spacing)
            let frame = CGRect(
                x: slotX + (selectedWidth - width) / 2,
                y: Self.padding,
                width: width,
                height: dotSize
            )

            let color: UIColor = isSelected ? .black : .gray200
            color.setFill()
            UIBezierPath(roundedRect: frame, cornerRadius: dotSize / 2).fill()
        }
    }
}
