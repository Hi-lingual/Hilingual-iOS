//
//  Modal.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 7/10/25.
//

import UIKit
import SnapKit

public final class Modal: UIView {
    
    private var buttons: [UIButton] = []
    
    // MARK: - UI Components
    
    private let modalSheetView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.clipsToBounds = true
        return view
    }()
    
    private let modalLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.head_sb_16)
        label.textColor = .black
        label.textAlignment = .center
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_r_14)
        label.textColor = .gray400
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()
    
    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.backgroundColor = .white
        stackView.axis = .vertical
        stackView.spacing = 8
        return stackView
    }()
    
    private var stackTopToLabel: Constraint?
    private var stackTopToSheet: Constraint?
    private var stackTopToSubtitle: Constraint?
    
    // MARK: - LifeCycle
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setStyle()
        setUI()
        setLayout()
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Setup Methods
    
    private func setStyle() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissModal))
        self.addGestureRecognizer(tap)
    }
    
    private func setUI() {
        addSubview(modalSheetView)
        modalSheetView.addSubviews(modalLabel, subtitleLabel, stackView)
    }
    
    private func setLayout() {
        modalSheetView.snp.makeConstraints {
            $0.leading.trailing.bottom.equalToSuperview()
        }
        
        modalLabel.snp.makeConstraints {
            $0.top.equalTo(modalSheetView).inset(24)
            $0.horizontalEdges.equalTo(modalSheetView).inset(16)
        }
        
        subtitleLabel.snp.makeConstraints {
            $0.top.equalTo(modalLabel.snp.bottom).offset(8)
            $0.horizontalEdges.equalTo(modalSheetView).inset(16)
        }
        
        stackView.snp.makeConstraints {
            self.stackTopToLabel = $0.top.equalTo(modalLabel.snp.bottom).offset(24).constraint
            self.stackTopToSubtitle = $0.top.equalTo(subtitleLabel.snp.bottom).offset(24).constraint
            self.stackTopToSheet = $0.top.equalTo(modalSheetView).offset(24).constraint

            $0.horizontalEdges.equalTo(modalSheetView).inset(16)
            $0.bottom.equalTo(modalSheetView).inset(62)
        }

        stackTopToSubtitle?.deactivate()
        stackTopToSheet?.deactivate()
        stackTopToLabel?.activate()
    }
    
    // MARK: - Public Methods
    
    private func setTitle(_ text: String?, subtitle: String? = nil) {
        modalLabel.text = text
        modalLabel.isHidden = (text == nil)
        
        subtitleLabel.text = subtitle
        subtitleLabel.isHidden = (subtitle == nil)
        
        if text == nil && subtitle == nil {
            stackTopToLabel?.deactivate()
            stackTopToSubtitle?.deactivate()
            stackTopToSheet?.activate()
            
        } else if subtitle == nil {
            stackTopToSheet?.deactivate()
            stackTopToSubtitle?.deactivate()
            stackTopToLabel?.activate()
            
        } else {
            stackTopToSheet?.deactivate()
            stackTopToLabel?.deactivate()
            stackTopToSubtitle?.activate()
        }
    }

    
    public struct Item {
        public let title: String
        public let image: UIImage?
        public let titleColor: UIColor
        public let handler: () -> Void

        public init(
            title: String,
            image: UIImage?,
            titleColor: UIColor = .gray700,
            handler: @escaping () -> Void
        ) {
            self.title = title
            self.image = image
            self.titleColor = titleColor
            self.handler = handler
        }
    }

    public func configure(title: String?, subtitle: String? = nil, items: [Item]) {
        setTitle(title, subtitle: subtitle)
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        buttons.removeAll()

        items.forEach { item in
            let button = UIButton(type: .system)
            var config = UIButton.Configuration.plain()

            let attributedTitle = AttributedString(item.title, attributes: AttributeContainer([
                .font: UIFont.pretendard(.body_m_14),
                .foregroundColor: item.titleColor
            ]))

            config.attributedTitle = attributedTitle
            config.image = item.image
            config.imagePadding = 8
            config.baseForegroundColor = .black
            config.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12)
            button.configuration = config
            button.contentHorizontalAlignment = .leading
            button.addAction(UIAction { _ in item.handler() }, for: .touchUpInside)
            stackView.addArrangedSubview(button)
            buttons.append(button)
        }
    }

    // MARK: - Animation
    
    public func showAnimation() {
        modalSheetView.transform = CGAffineTransform(translationX: 0, y: modalSheetView.frame.height)
        self.backgroundColor = .clear
        UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseOut]) {
            self.modalSheetView.transform = .identity
            self.backgroundColor = UIColor.dim
        }
    }
    
    @objc public func dismissModal() {
        UIView.animate(withDuration: 0.2, animations: {
            self.modalSheetView.transform = CGAffineTransform(translationX: 0, y: self.modalSheetView.frame.height)
            self.backgroundColor = UIColor.dim.withAlphaComponent(0)
        }, completion: { _ in
            self.isHidden = true
        })
    }
}
