//
//  WrapUpSnowView.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 12/5/26.
//

import UIKit
import SnapKit

final class WrapUpSnowView: UIView {

    // MARK: - Properties

    private let particleView = WrapUpParticleView(style: .snow)
    private var displayLink: CADisplayLink?
    private lazy var animationTarget = WrapUpSnowAnimationTarget(view: self)

    // MARK: - Life Cycle

    override init(frame: CGRect) {
        super.init(frame: frame)

        setUI()
        setLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        if window == nil {
            stopAnimation()
        } else {
            startAnimation()
        }
    }

    deinit {
        displayLink?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Setup Methods

    private func setUI() {
        backgroundColor = .clear
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true

        addSubview(particleView)

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(stopAnimation),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(startAnimation),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(motionSettingDidChange),
            name: UIAccessibility.reduceMotionStatusDidChangeNotification,
            object: nil
        )
    }

    private func setLayout() {
        particleView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
    }

    // MARK: - Animation

    @objc private func startAnimation() {
        guard window != nil, displayLink == nil else { return }

        let link = CADisplayLink(
            target: animationTarget,
            selector: #selector(WrapUpSnowAnimationTarget.tick)
        )

        link.preferredFrameRateRange = CAFrameRateRange(
            minimum: 15,
            maximum: 30,
            preferred: 30
        )

        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    @objc private func stopAnimation() {
        displayLink?.invalidate()
        displayLink = nil
    }

    @objc private func motionSettingDidChange() {
        if UIAccessibility.isReduceMotionEnabled {
            stopAnimation()
            particleView.update(time: 0)
        } else {
            startAnimation()
        }
    }

    fileprivate func updateSnow() {
        particleView.update(
            time: UIAccessibility.isReduceMotionEnabled
                ? 0
                : CACurrentMediaTime()
        )
    }
}

private final class WrapUpSnowAnimationTarget: NSObject {

    weak var view: WrapUpSnowView?

    init(view: WrapUpSnowView) {
        self.view = view
    }

    @objc func tick() {
        view?.updateSnow()
    }
}
