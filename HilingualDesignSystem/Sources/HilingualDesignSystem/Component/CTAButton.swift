//
//  CTAButton.swift
//  HilingualPresentation
//
//  Created by 조영서 on 7/5/25.
//

import UIKit
import SnapKit

public final class CTAButton: UIButton {
    
    // MARK: - Properties
    
    private let dimsWhenDisabled: Bool
    
    // MARK: - UI Components
    
    private let textLabel = UILabel()
    
    // MARK: - Lifecycle
    
    public override var isEnabled: Bool {
        didSet {
            if dimsWhenDisabled, oldValue != isEnabled {
                updateBackgroundColor(animated: window != nil)
            }
        }
    }

    public init(title: String, image: UIImage? = nil, dimsWhenDisabled: Bool = false) {
        self.dimsWhenDisabled = dimsWhenDisabled
        super.init(frame: .zero)
        setupStyle()
        setupLayout()
        configure(title: title, image: image)

        self.isEnabled = !dimsWhenDisabled

        if dimsWhenDisabled {
            updateBackgroundColor(animated: false)
        } else {
            backgroundColor = .hilingualBlack
        }
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup Methods
    
    private func setupLayout() {
        snp.makeConstraints {
            $0.height.equalTo(56)
        }
    }
    
    private func setupStyle() {
            layer.cornerRadius = 8
            clipsToBounds = true

            titleLabel?.font = .pretendard(.body_m_16)
            setTitleColor(.white, for: .normal)
            imageView?.contentMode = .scaleAspectFit

            contentHorizontalAlignment = .center
            semanticContentAttribute = .forceLeftToRight
        }

    private func configure(title: String, image: UIImage?) {
        setAttributedTitle(.pretendard(.body_m_16, text: title), for: .normal)

        guard let image else {
            setImage(nil, for: .normal)
            return
        }
        titleEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: -8)
        setImage(image, for: .normal)
        setImage(image, for: .highlighted)
        setImage(image, for: .selected)
        setImage(image, for: .disabled)
    }

    // MARK: - Private Methods
    
    private func updateBackgroundColor(animated: Bool = false) {
        let nextColor: UIColor = isEnabled ? .hilingualBlack : .gray300
        guard animated else {
            backgroundColor = nextColor
            return
        }

        UIView.animate(
            withDuration: 0.25,
            delay: 0,
            options: [.allowUserInteraction, .beginFromCurrentState]
        ) {
            self.backgroundColor = nextColor
        }
    }
    
    // MARK: - Public Methods
    
    public override func setTitle(_ title: String?, for state: UIControl.State) {
        guard let title else {
            super.setTitle(nil, for: state)
            return
        }
        super.setAttributedTitle(.pretendard(.body_m_16, text: title), for: state)
    }
}
