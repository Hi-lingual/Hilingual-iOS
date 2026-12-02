//
//  Chip.swift
//  HilingualPresentation
//
//  Created by 신혜연 on 7/6/25.
//

import UIKit
import SnapKit

public enum ChipSize {
    case small
    case large

    var font: UIFont {
        switch self {
        case .small: return .pretendard(.cap_r_12)
        case .large: return .pretendard(.body_sb_14)
        }
    }

    var cornerRadius: CGFloat {
        switch self {
        case .small: return 10
        case .large: return 16
        }
    }

    var imageSize: CGFloat {
        switch self {
        case .small: return 24
        case .large: return 36
        }
    }

    var verticalInset: CGFloat {
        switch self {
        case .small: return 2.5
        case .large: return 6
        }
    }

    var horizontalInset: CGFloat {
        switch self {
        case .small: return 6
        case .large: return 12
        }
    }
}

public final class Chip: UIView {

    public enum Content {
        case text(String, textColor: UIColor, backgroundColor: UIColor)
        case image(UIImage?)
    }

    // MARK: - Properties

    private let label = UILabel()
    private let imageView = UIImageView()

    // MARK: - Lifecycle

    public init(content: Content, size: ChipSize = .small) {
        super.init(frame: .zero)

        layer.cornerRadius = size.cornerRadius
        clipsToBounds = true

        switch content {
        case .image(let image):
            backgroundColor = .clear
            imageView.image = image
            imageView.contentMode = .scaleAspectFit
            addSubview(imageView)
            imageView.snp.makeConstraints {
                $0.edges.equalToSuperview()
                $0.size.equalTo(size.imageSize)
            }

        case .text(let title, let textColor, let backgroundColor):
            self.backgroundColor = backgroundColor
            label.text = title
            label.textColor = textColor
            label.font = size.font
            label.textAlignment = .center
            label.numberOfLines = 1
            addSubview(label)
            label.snp.makeConstraints {
                $0.center.equalToSuperview()
                $0.verticalEdges.equalToSuperview().inset(size.verticalInset)
                $0.horizontalEdges.equalToSuperview().inset(size.horizontalInset)
            }
        }
    }

    public required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
