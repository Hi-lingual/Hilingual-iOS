import UIKit
import SnapKit

final class PlanOptionView: UIControl {

    private enum Metric {
        static let defaultHeight: CGFloat = 48
        static let expandedHeight: CGFloat = 60
        static let radioSize: CGFloat = 20
        static let radioDotSize: CGFloat = 8
    }

    override var isSelected: Bool {
        didSet { updateSelection() }
    }

    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        view.isUserInteractionEnabled = false
        return view
    }()

    private let radioView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = Metric.radioSize / 2
        view.isUserInteractionEnabled = false
        return view
    }()

    private let radioDotView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = Metric.radioDotSize / 2
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.body_m_16)
        label.textColor = .black
        return label
    }()

    private let priceLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.head_sb_16)
        label.textColor = .black
        return label
    }()

    private let subPriceLabel: UILabel = {
        let label = UILabel()
        label.font = .pretendard(.cap_r_12)
        label.textColor = .gray400
        return label
    }()

    private let priceStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .trailing
        stackView.isUserInteractionEnabled = false
        return stackView
    }()

    private let badgeView: LowestPriceBadgeView = {
        let view = LowestPriceBadgeView()
        view.isUserInteractionEnabled = false
        return view
    }()

    private var heightConstraint: Constraint?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUI()
        setLayout()
        updateSelection()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(title: String, price: String, subPrice: String? = nil, showsBadge: Bool = false) {
        titleLabel.text = title
        priceLabel.text = price
        subPriceLabel.text = subPrice
        subPriceLabel.isHidden = subPrice == nil
        badgeView.isHidden = !showsBadge
        heightConstraint?.update(offset: subPrice == nil ? Metric.defaultHeight : Metric.expandedHeight)
    }

    private func setUI() {
        isAccessibilityElement = true

        addSubviews(cardView, radioView, titleLabel, priceStackView, badgeView)
        radioView.addSubview(radioDotView)
        priceStackView.addArrangedSubview(priceLabel)
        priceStackView.addArrangedSubview(subPriceLabel)
    }

    private func setLayout() {
        snp.makeConstraints {
            heightConstraint = $0.height.equalTo(Metric.defaultHeight).constraint
        }

        cardView.snp.makeConstraints {
            $0.edges.equalToSuperview()
        }

        radioView.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(12)
            $0.centerY.equalToSuperview()
            $0.size.equalTo(Metric.radioSize)
        }

        radioDotView.snp.makeConstraints {
            $0.center.equalToSuperview()
            $0.size.equalTo(Metric.radioDotSize)
        }

        titleLabel.snp.makeConstraints {
            $0.leading.equalTo(radioView.snp.trailing).offset(8)
            $0.centerY.equalToSuperview()
        }

        priceStackView.snp.makeConstraints {
            $0.trailing.equalToSuperview().inset(12)
            $0.centerY.equalToSuperview()
            $0.leading.greaterThanOrEqualTo(titleLabel.snp.trailing).offset(8)
        }

        badgeView.snp.makeConstraints {
            $0.leading.equalToSuperview().inset(12)
            $0.centerY.equalTo(snp.top)
        }
    }

    private func updateSelection() {
        cardView.layer.borderWidth = isSelected ? 2 : 1
        cardView.layer.borderColor = isSelected ? UIColor.black.cgColor : UIColor.gray200.cgColor
        radioView.backgroundColor = isSelected ? .black : .white
        radioView.layer.borderWidth = isSelected ? 0 : 2
        radioView.layer.borderColor = UIColor.gray300.cgColor
        radioDotView.isHidden = !isSelected
    }
}
