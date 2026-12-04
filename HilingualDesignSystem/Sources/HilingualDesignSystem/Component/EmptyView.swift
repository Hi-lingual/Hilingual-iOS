//
//  EmptyView.swift
//  HilingualPresentation
//
//  Created by 조영서 on 8/15/25.
//

import UIKit
import SnapKit

public final class EmptyView: UIView {
    
    // MARK: - UI Components
    
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.textColor = .gray500
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()
    
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .center
        return stack
    }()
    
    // MARK: - Initializer
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setUI()
        setLayout()
    }
    
    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup Methods
    
    private func setUI() {
        addSubview(stackView)
        stackView.addArrangedSubviews(
            imageView,
            messageLabel
        )
    }
    
    private func setLayout() {
        stackView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }
        
        imageView.snp.makeConstraints {
            $0.width.equalTo(200)
            $0.height.equalTo(100)
        }
    }
    
    // MARK: - Configure
    
    public func configure(
        message: String,
        image: UIImage? = nil,
        font: UIFont = .pretendard(.head_r_18)
    ) {
        messageLabel.text = message
        messageLabel.font = font

        if let image {
            imageView.image = image
        }
    }
}
