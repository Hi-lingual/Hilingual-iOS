import UIKit
import SnapKit

final class MembershipStatusChip: BaseUIView {

    enum Style {
        case inUse
        case scheduledCancel
        case renewalFailed

        var title: String {
            switch self {
            case .inUse:
                return "이용 중"
            case .scheduledCancel:
                return "해지 예정"
            case .renewalFailed:
                return "갱신 실패"
            }
        }

        var textColor: UIColor {
            switch self {
            case .inUse:
                return .hilingualBlue
            case .scheduledCancel:
                return .black
            case .renewalFailed:
                return .alertRed
            }
        }

        var backgroundColor: UIColor {
            switch self {
            case .inUse:
                return .hilingualBlue50
            case .scheduledCancel:
                return .gray200
            case .renewalFailed:
                return UIColor.alertRed.withAlphaComponent(0.15)
            }
        }
    }

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_m_12)
        label.textAlignment = .center
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    init(style: Style = .inUse) {
        super.init(frame: .zero)
        configure(style: style)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setUI() {
        layer.cornerRadius = 12
        setContentHuggingPriority(.required, for: .horizontal)
        setContentCompressionResistancePriority(.required, for: .horizontal)
        addSubview(titleLabel)
    }

    override func setLayout() {
        snp.makeConstraints {
            $0.height.equalTo(24)
        }

        titleLabel.snp.makeConstraints {
            $0.centerY.equalToSuperview()
            $0.horizontalEdges.equalToSuperview().inset(10)
        }
    }

    func configure(style: Style) {
        titleLabel.text = style.title
        titleLabel.textColor = style.textColor
        backgroundColor = style.backgroundColor
    }
}
