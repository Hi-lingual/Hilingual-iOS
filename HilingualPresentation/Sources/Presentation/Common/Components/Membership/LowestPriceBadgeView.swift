import UIKit
import SnapKit

final class LowestPriceBadgeView: BaseUIView {

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "최저가"
        label.font = .pretendard(.body_m_12)
        label.textColor = .white
        return label
    }()

    override func setUI() {
        backgroundColor = .hilingualOrange
        layer.cornerRadius = 10
        addSubview(titleLabel)
    }

    override func setLayout() {
        snp.makeConstraints {
            $0.width.equalTo(48)
            $0.height.equalTo(20)
        }

        titleLabel.snp.makeConstraints {
            $0.center.equalToSuperview()
        }
    }
}
