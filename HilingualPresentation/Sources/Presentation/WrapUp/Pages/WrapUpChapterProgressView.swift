//
//  WrapUpChapterProgressView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/3/26.
//


import UIKit
import SnapKit

final class WrapUpChapterProgressView: BaseUIView {

    // MARK: - Properties

    private var currentChapter: Int

    private let progressStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 4
        stackView.distribution = .fillEqually
        return stackView
    }()

    private var progressViews: [UIView] = []

    // MARK: - Life Cycle

    init(currentChapter: Int = 1) {
        self.currentChapter = currentChapter
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup Methods

    override func setUI() {
        for index in 1...6 {
            let progressView = UIView()
            progressView.layer.cornerRadius = 2

            progressViews.append(progressView)
            progressStackView.addArrangedSubview(progressView)
        }

        updateProgress()
    }

    override func setLayout() {
        addSubview(progressStackView)

        progressStackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
            $0.height.equalTo(4)
        }
    }

    // MARK: - Configuration

    func updateChapter(_ chapter: Int) {
        currentChapter = chapter
        updateProgress()
    }

    private func updateProgress() {
        progressViews.enumerated().forEach { index, progressView in
            progressView.backgroundColor = index == currentChapter - 1
                ? .white
                : .white.withAlphaComponent(0.5)
        }
    }
}
